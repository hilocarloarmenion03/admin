-- Owner authority is an independently verified mandate on an existing HQ executive identity.
create schema hq_owner_finance;
revoke all on schema hq_owner_finance from public,anon,authenticated,service_role;
create table hq_owner_finance.mandate(user_id uuid primary key references auth.users(id),assigned_at timestamptz not null,identity_ref text not null check(length(btrim(identity_ref)) between 1 and 200),valid_from timestamptz not null,valid_until timestamptz not null,revoked_at timestamptz,check(valid_until>valid_from));
create unique index hq_single_owner_mandate on hq_owner_finance.mandate((true)) where revoked_at is null;
create table hq_owner_finance.route(department text primary key check(department in ('anime','merch')),dataset text unique not null references hq_warehouse.transfer_route,cases jsonb not null default '[]',observed_at timestamptz,request_id bigint,requested_at timestamptz,pending uuid,next_attempt timestamptz not null default now(),failures integer not null default 0,check((request_id is null)=(requested_at is null)),check(jsonb_typeof(cases)='array'));
insert into hq_owner_finance.route(department,dataset) values('anime','anime_subscriptions_monthly'),('merch','merch_sales_monthly');
create table hq_owner_finance.command(id uuid primary key,department text not null references hq_owner_finance.route,kind text not null check(kind in ('budget','decision')),owner_id uuid not null,mandate_digest text not null,packet jsonb not null,digest text not null,source_packet jsonb,recorded_at timestamptz not null default statement_timestamp(),first_sent_at timestamptz);
create table hq_owner_finance.receipt(command_id uuid primary key references hq_owner_finance.command,result text not null check(result in ('applied','rejected')),remote_at timestamptz,recorded_at timestamptz not null default statement_timestamp());
alter table hq_owner_finance.mandate enable row level security;
alter table hq_owner_finance.route enable row level security;
alter table hq_owner_finance.command enable row level security;
alter table hq_owner_finance.receipt enable row level security;
revoke all on all tables in schema hq_owner_finance from public,anon,authenticated,service_role;
create function hq_owner_finance.digest(p jsonb) returns text language sql immutable set search_path='' as $$select encode(sha256(convert_to(p::text,'UTF8')),'hex')$$;
create function hq_owner_finance.email_digest(p text) returns text language sql immutable set search_path='' as $$select encode(sha256(convert_to(lower(btrim(p)),'UTF8')),'hex')$$;
create function hq_owner_finance.current_mandate(p_id uuid) returns jsonb language sql stable security invoker set search_path='' set timezone='UTC' as $$
select to_jsonb(m) from hq_owner_finance.mandate m join public.staff_roles s on s.user_id=m.user_id and s.role='executive' and s.created_at=m.assigned_at join auth.users u on u.id=m.user_id where m.user_id=p_id and m.revoked_at is null and m.valid_from<=now() and m.valid_until>now() and u.email_confirmed_at is not null and u.email is not null
$$;
create function public.hq_owner_access() returns boolean language sql stable security definer set search_path='' as $$select hq_owner_finance.current_mandate(auth.uid()) is not null$$;
create function public.hq_owner_workspace() returns jsonb language plpgsql stable security definer set search_path='' set timezone='UTC' as $$
declare actor_id uuid:=auth.uid();begin
 if hq_owner_finance.current_mandate(actor_id) is null then raise insufficient_privilege;end if;
 return jsonb_build_object('routes',(select jsonb_agg(jsonb_build_object('department',r.department,'fresh',coalesce(r.observed_at>now()-interval '5 minutes',false),'observed_at',r.observed_at,'cases',case when r.observed_at>now()-interval '5 minutes' then r.cases else '[]'::jsonb end) order by r.department) from hq_owner_finance.route r),'history',(select coalesce(jsonb_agg(jsonb_build_object('id',c.id,'department',c.department,'kind',c.kind,'packet',c.packet-'owner_email_digest','source_packet',c.source_packet,'recorded_at',c.recorded_at,'state',coalesce(z.result,'awaiting_department'),'remote_at',z.remote_at) order by c.recorded_at desc),'[]'::jsonb) from (select * from hq_owner_finance.command order by recorded_at desc limit 100)c left join hq_owner_finance.receipt z on z.command_id=c.id));
end $$;
create function public.hq_owner_budget(p_id uuid,p_department text,p_related text,p_label text,p_ceiling bigint,p_reference text,p_until timestamptz) returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare actor_id uuid:=auth.uid();m jsonb;body jsonb;
begin
 m:=hq_owner_finance.current_mandate(actor_id);if m is null then raise insufficient_privilege;end if;
 if p_id is null or p_department is null or p_department not in ('anime','merch') or p_ceiling is null or p_ceiling not between 1 and 100000000000 or length(btrim(coalesce(p_related,''))) not between 1 and 200 or length(btrim(coalesce(p_label,''))) not between 1 and 160 or length(btrim(coalesce(p_reference,''))) not between 1 and 200 or p_until is null or p_until<=now()+interval '10 minutes' or p_until>now()+interval '90 days' or p_until>(m->>'valid_until')::timestamptz then raise exception 'Invalid budget authorization';end if;
 perform 1 from hq_owner_finance.route where department=p_department for update;
 if exists(select 1 from hq_owner_finance.command c left join hq_owner_finance.receipt z on z.command_id=c.id where c.department=p_department and c.kind='budget' and c.packet->>'related_ref'=btrim(p_related) and z.result is distinct from 'rejected') then raise exception 'Existing related budget; amendments require review';end if;
 body:=jsonb_build_object('id',p_id,'kind','budget','apply_by',least(now()+interval '10 minutes',(m->>'valid_until')::timestamptz),'owner_id',actor_id,'owner_ref',m->>'identity_ref','decision_ref',btrim(p_reference),'valid_until',p_until,'related_ref',btrim(p_related),'label',btrim(p_label),'ceiling',p_ceiling);
 insert into hq_owner_finance.command(id,department,kind,owner_id,mandate_digest,packet,digest) values(p_id,p_department,'budget',actor_id,hq_owner_finance.digest(m),body,hq_owner_finance.digest(body));return p_id;
end $$;
create function public.hq_owner_decide(p_id uuid,p_department text,p_case uuid,p_digest text,p_approved boolean,p_reference text) returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare actor_id uuid:=auth.uid();m jsonb;r hq_owner_finance.route;entry jsonb;source jsonb;body jsonb;own_hash text;until_at timestamptz;
begin
 m:=hq_owner_finance.current_mandate(actor_id);if m is null then raise insufficient_privilege;end if;
 if p_id is null or p_case is null or p_approved is null or coalesce(p_digest,'') !~ '^[a-f0-9]{64}$' or length(btrim(coalesce(p_reference,''))) not between 1 and 200 then raise exception 'Invalid decision';end if;
 select * into strict r from hq_owner_finance.route where department=p_department for update;
 if r.observed_at is null or r.observed_at<=now()-interval '5 minutes' then raise exception 'Current department evidence unavailable';end if;
 select value into entry from jsonb_array_elements(r.cases) where value->>'id'=p_case::text;
 source:=entry->'packet';
 if source is null or entry->>'digest' is distinct from p_digest or hq_owner_finance.digest(source) is distinct from p_digest then raise exception 'Exact current submission required';end if;
 select hq_owner_finance.email_digest(u.email) into own_hash from auth.users u where u.id=actor_id;
 if own_hash is null or own_hash=source->>'requester' or exists(select 1 from jsonb_array_elements(source->'reviews') x where x->>'reviewer'=own_hash) then raise exception 'Owner must be independent';end if;
 if exists(select 1 from hq_owner_finance.command c left join hq_owner_finance.receipt z on z.command_id=c.id where c.department=p_department and c.kind='decision' and c.packet->>'request_id'=p_case::text and z.result is distinct from 'rejected') then raise exception 'Decision already recorded';end if;
 until_at:=least(now()+interval '24 hours',(source->>'expires_at')::timestamptz,(m->>'valid_until')::timestamptz);
 if until_at<=now()+interval '2 minutes' then raise exception 'Insufficient decision validity';end if;
 body:=jsonb_build_object('id',p_id,'kind','decision','apply_by',least(now()+interval '10 minutes',until_at),'owner_id',actor_id,'owner_ref',m->>'identity_ref','decision_ref',btrim(p_reference),'valid_until',until_at,'request_id',p_case,'submission_digest',p_digest,'owner_email_digest',own_hash,'approved',p_approved);
 insert into hq_owner_finance.command(id,department,kind,owner_id,mandate_digest,packet,digest,source_packet) values(p_id,p_department,'decision',actor_id,hq_owner_finance.digest(m),body,hq_owner_finance.digest(body),source);return p_id;
end $$;
create function hq_owner_finance.accept_response(p_department text,p_project text,p_checked timestamptz,p_pending uuid,p_body jsonb) returns void language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare entry jsonb;body jsonb;review_row jsonb;seen uuid[]:='{}';k uuid;receipt_data jsonb;cmd hq_owner_finance.command;remote_time timestamptz;review_kinds text[];
begin
 if jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','receipt','cases']) or p_body-array['version','project','checked_at','receipt','cases']<>'{}'::jsonb or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project or (p_body->>'checked_at')::timestamptz is distinct from p_checked or p_checked<now()-interval '3 minutes' or jsonb_typeof(p_body->'cases') is distinct from 'array' or jsonb_array_length(p_body->'cases')>50 then raise exception 'Invalid financial response';end if;
 for entry in select value from jsonb_array_elements(p_body->'cases') loop
 body:=entry->'packet';k:=(entry->>'id')::uuid;
 if jsonb_typeof(entry) is distinct from 'object' or not(entry ?& array['id','digest','packet']) or entry-array['id','digest','packet']<>'{}'::jsonb or k is null or k=any(seen) or jsonb_typeof(body) is distinct from 'object' or hq_owner_finance.digest(body) is distinct from entry->>'digest' or not(body ?& array['id','item_id','revision','title','offer_digest','stage','budget_id','budget_label','budget_ceiling','amount','quantity','exclusive','scope','expires_at','requester','reviews']) or body-array['id','item_id','revision','title','offer_digest','stage','budget_id','budget_label','budget_ceiling','amount','quantity','exclusive','scope','expires_at','requester','reviews']<>'{}'::jsonb or body->>'id' is distinct from k::text or (body->>'revision')::integer<1 or (body->>'amount')::bigint not between 1 and 100000000000 or (body->>'budget_ceiling')::bigint not between (body->>'amount')::bigint and 100000000000 or (body->>'quantity')::integer not between 1 and 1000000 or jsonb_typeof(body->'exclusive') is distinct from 'boolean' or length(coalesce(body->>'title','')) not between 1 and 300 or length(coalesce(body->>'budget_label','')) not between 1 and 160 or length(coalesce(body->>'scope','')) not between 1 and 2000 or coalesce(body->>'requester','') !~ '^[a-f0-9]{64}$' or coalesce(body->>'offer_digest','') !~ '^[a-f0-9]{64}$' or jsonb_typeof(body->'reviews') is distinct from 'array' or jsonb_array_length(body->'reviews')<>2 or (body->>'expires_at')::timestamptz is null then raise exception 'Invalid commitment packet';end if;
 seen:=array_append(seen,k);review_kinds:='{}';
 for review_row in select value from jsonb_array_elements(body->'reviews') loop
 if jsonb_typeof(review_row) is distinct from 'object' or not(review_row ?& array['kind','reviewer','evidence','recorded_at']) or review_row-array['kind','reviewer','evidence','recorded_at']<>'{}'::jsonb or review_row->>'kind' is null or review_row->>'kind' not in ('rights','finance') or review_row->>'kind'=any(review_kinds) or coalesce(review_row->>'reviewer','') !~ '^[a-f0-9]{64}$' or review_row->>'reviewer'=body->>'requester' or length(coalesce(review_row->>'evidence','')) not between 1 and 300 or (review_row->>'recorded_at')::timestamptz is null then raise exception 'Invalid supporting review';end if;
 review_kinds:=array_append(review_kinds,review_row->>'kind');end loop;end loop;
 receipt_data:=p_body->'receipt';
 if p_pending is null then if receipt_data<>'null'::jsonb then raise exception 'Unexpected receipt';end if;
 else select * into strict cmd from hq_owner_finance.command where id=p_pending and department=p_department;
 remote_time:=(receipt_data->>'recorded_at')::timestamptz;
 if jsonb_typeof(receipt_data) is distinct from 'object' or not(receipt_data ?& array['id','digest','result','recorded_at']) or receipt_data-array['id','digest','result','recorded_at']<>'{}'::jsonb or receipt_data->>'id' is distinct from p_pending::text or receipt_data->>'digest' is distinct from cmd.digest or receipt_data->>'result' is null or receipt_data->>'result' not in ('applied','rejected') or remote_time is null or remote_time<cmd.recorded_at or remote_time>now()+interval '10 seconds' then raise exception 'Invalid financial receipt';end if;
 insert into hq_owner_finance.receipt(command_id,result,remote_at) values(p_pending,receipt_data->>'result',remote_time) on conflict(command_id) do nothing;
 end if;
 update hq_owner_finance.route set cases=p_body->'cases',observed_at=p_checked where department=p_department;
end $$;
create function hq_owner_finance.run_exchange() returns integer language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare j hq_owner_finance.route;cfg hq_warehouse.transfer_route;reply net._http_response;cmd hq_owner_finance.command;packet jsonb;ts timestamptz;expiry bigint;message text;signature text;req bigint;pending_id uuid;handled integer:=0;
begin
 for j in select * from hq_owner_finance.route where next_attempt<=now() order by next_attempt for update skip locked loop
 begin
 select * into strict cfg from hq_warehouse.transfer_route where dataset=j.dataset;
 if j.request_id is not null then
 select * into reply from net._http_response where id=j.request_id;
 if not found and now()<j.requested_at+interval '2 minutes' then continue;end if;
 if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>400000 then raise exception 'Department unavailable';end if;
 perform hq_owner_finance.accept_response(j.department,cfg.project_ref,j.requested_at,j.pending,reply.content::jsonb);
 delete from net._http_response where id=j.request_id;
 update hq_owner_finance.route set request_id=null,requested_at=null,pending=null,failures=0,next_attempt=now() where department=j.department;handled:=handled+1;continue;end if;
 pending_id:=null;
 select c.* into cmd from hq_owner_finance.command c where c.department=j.department and not exists(select 1 from hq_owner_finance.receipt z where z.command_id=c.id) order by c.recorded_at limit 1;
 if found then
 if cmd.first_sent_at is null and (hq_owner_finance.digest(hq_owner_finance.current_mandate(cmd.owner_id)) is distinct from cmd.mandate_digest or (cmd.packet->>'apply_by')::timestamptz<=now()) then insert into hq_owner_finance.receipt(command_id,result) values(cmd.id,'rejected');
 else pending_id:=cmd.id;update hq_owner_finance.command set first_sent_at=coalesce(first_sent_at,clock_timestamp()) where id=pending_id;end if;end if;
 ts:=clock_timestamp();packet:=jsonb_build_object('checked_at',ts,'command',case when pending_id is null then null else cmd.packet end);
 expiry:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;message:=concat_ws('|','loxada-owner-finance-v1',cfg.project_ref,hq_owner_finance.digest(packet),expiry);
 select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=cfg.signing_secret;
 req:=net.http_post(url=>'https://'||cfg.project_ref||'.supabase.co/rest/v1/rpc/department_owner_exchange',headers=>jsonb_build_object('Content-Type','application/json','apikey',cfg.public_api_key),body=>jsonb_build_object('p_project',cfg.project_ref,'p_payload',packet,'p_expires',expiry,'p_signature',signature),timeout_milliseconds=>15000);
 update hq_owner_finance.route set request_id=req,requested_at=ts,pending=pending_id,next_attempt=now()+interval '30 seconds' where department=j.department;handled:=handled+1;
 exception when others then
 if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
 update hq_owner_finance.route set request_id=null,requested_at=null,pending=null,failures=least(failures+1,1000000),next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where department=j.department;
 end;end loop;return handled;
end $$;
create function hq_owner_finance.revoke_staff() returns trigger language plpgsql security definer set search_path='' as $$
begin if tg_op='UPDATE' and new.user_id is not distinct from old.user_id and new.role is not distinct from old.role and new.created_at is not distinct from old.created_at then return new;end if;
update hq_owner_finance.mandate set revoked_at=statement_timestamp() where user_id=old.user_id and revoked_at is null;if tg_op='UPDATE' then return new;end if;return old;end $$;
create trigger hq_owner_staff_revocation after delete or update on public.staff_roles for each row execute function hq_owner_finance.revoke_staff();
revoke all on all functions in schema hq_owner_finance from public,anon,authenticated,service_role;
revoke all on function public.hq_owner_access(),public.hq_owner_workspace(),public.hq_owner_budget(uuid,text,text,text,bigint,text,timestamptz),public.hq_owner_decide(uuid,text,uuid,text,boolean,text) from public,anon,authenticated,service_role;
grant execute on function public.hq_owner_access(),public.hq_owner_workspace(),public.hq_owner_budget(uuid,text,text,text,bigint,text,timestamptz),public.hq_owner_decide(uuid,text,uuid,text,boolean,text) to authenticated;
select cron.schedule('hq-owner-finance-exchange','* * * * *','select hq_owner_finance.run_exchange()');
