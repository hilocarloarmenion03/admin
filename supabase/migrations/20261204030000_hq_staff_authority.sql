-- HQ authority requests and signed delivery. No Owner or staff-role creation.
create schema hq_authority;
revoke all on schema hq_authority from public,anon,authenticated,service_role;
create table hq_authority.route(
 department text primary key check(department in ('manga','anime','merch')),dataset text not null unique references hq_warehouse.transfer_route,
 staff jsonb not null default '[]',observed_at timestamptz,request_id bigint,requested_at timestamptz,pending uuid,next_attempt timestamptz not null default now(),failures integer not null default 0,
 check((request_id is null)=(requested_at is null)),check(jsonb_typeof(staff)='array')
);
insert into hq_authority.route(department,dataset) values('manga','manga_book_sales_monthly'),('anime','anime_subscriptions_monthly'),('merch','merch_sales_monthly');
create table hq_authority.request(
 id uuid primary key,department text not null references hq_authority.route,target uuid not null,target_email text not null,assigned_at timestamptz not null,
 scope text not null,action text not null check(action in ('grant','revoke')),expected_digest text not null check(expected_digest ~ '^[a-f0-9]{64}$'),
 authority_ref text not null check(length(btrim(authority_ref)) between 1 and 200),reason text not null check(length(btrim(reason)) between 1 and 400),
 valid_until timestamptz,requested_by uuid not null,requester_since timestamptz not null,requested_at timestamptz not null default statement_timestamp(),expires_at timestamptz not null,
 check((action='grant')=(valid_until is not null)),check(expires_at>requested_at)
);
create table hq_authority.application(
 request_id uuid primary key references hq_authority.request,actor uuid not null,actor_since timestamptz not null,
 command jsonb not null,digest text not null check(digest ~ '^[a-f0-9]{64}$'),recorded_at timestamptz not null default statement_timestamp(),first_sent_at timestamptz
);
create table hq_authority.resolution(
 request_id uuid primary key references hq_authority.request,result text not null check(result in ('applied','rejected','cancelled')),recorded_at timestamptz not null default statement_timestamp(),remote_at timestamptz,actor uuid
);
alter table hq_authority.route enable row level security;
alter table hq_authority.request enable row level security;
alter table hq_authority.application enable row level security;
alter table hq_authority.resolution enable row level security;
revoke all on all tables in schema hq_authority from public,anon,authenticated,service_role;
create function hq_authority.scopes(p_department text) returns text[] language sql immutable set search_path='' as $$
select case p_department
 when 'manga' then array['finance_report','disclosure_proposal','statement_review','payout_prepare','payout_authorize','payout_verify']
 when 'anime' then array['finance_report','disclosure_proposal','disclosure_findings','commercial_rights','commercial_finance','commercial_routine','commercial_acceptance','commercial_payment']
 when 'merch' then array['finance_report','disclosure_findings','commercial_rights','commercial_finance','commercial_routine','commercial_acceptance','commercial_payment']
 else array[]::text[] end$$;
create function hq_authority.fingerprint(p jsonb) returns text language sql immutable set search_path='' as $$select encode(sha256(convert_to(p::text,'UTF8')),'hex')$$;
create function hq_authority.current_staff(p_id uuid,p_role text,p_since timestamptz) returns boolean language sql stable security invoker set search_path='' as $$
select exists(select 1 from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=p_id and s.role=p_role and s.created_at=p_since and u.email_confirmed_at is not null)
$$;
create function public.hq_authority_workspace() returns jsonb language plpgsql stable security definer set search_path='' set timezone='UTC' as $$
declare viewer uuid:=auth.uid();role_name text;begin
 select s.role into role_name from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=viewer and u.email_confirmed_at is not null;
 if role_name is null or role_name not in ('executive','tech_admin') then raise insufficient_privilege;end if;
 return jsonb_build_object('routes',(select jsonb_agg(jsonb_build_object('department',r.department,'observed_at',r.observed_at,'fresh',coalesce(r.observed_at>now()-interval '5 minutes',false),'staff',case when r.observed_at>now()-interval '5 minutes' then r.staff else '[]'::jsonb end,'failures',r.failures) order by r.department) from hq_authority.route r),
 'requests',(select coalesce(jsonb_agg(jsonb_build_object('id',q.id,'department',q.department,'email',q.target_email,'scope',q.scope,'action',q.action,'authority_ref',q.authority_ref,'reason',q.reason,'valid_until',q.valid_until,'requested_at',q.requested_at,'expires_at',q.expires_at,'requested_by',u.email,'state',coalesce(z.result,case when a.request_id is not null then 'awaiting_department' when q.expires_at<=now() then 'expired' else 'pending' end),'applied_at',z.remote_at,'can_act',case when role_name='executive' then viewer=q.requested_by else viewer<>q.requested_by and lower(coalesce((select email from auth.users where id=viewer),''))<>lower(q.target_email) end) order by q.requested_at desc),'[]'::jsonb)
 from (select * from hq_authority.request order by requested_at desc limit 100) q left join hq_authority.application a on a.request_id=q.id left join hq_authority.resolution z on z.request_id=q.id left join auth.users u on u.id=q.requested_by));
end $$;
create function public.hq_request_authority(p_id uuid,p_department text,p_target uuid,p_scope text,p_action text,p_digest text,p_reference text,p_reason text,p_until timestamptz) returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare viewer uuid;route_row hq_authority.route;target_row jsonb;scope_row jsonb;since_at timestamptz;
begin
 viewer:=hq_staff_access.require_role('executive');select created_at into strict since_at from public.staff_roles where user_id=viewer;
 if p_id is null or p_target is null or p_scope is null or not(p_scope=any(hq_authority.scopes(p_department))) or p_action is null or p_action not in ('grant','revoke') or coalesce(p_digest,'') !~ '^[a-f0-9]{64}$' or length(btrim(coalesce(p_reference,''))) not between 1 and 200 or length(btrim(coalesce(p_reason,''))) not between 1 and 400 or (p_action='grant' and (p_until is null or p_until<=now()+interval '10 minutes' or p_until>now()+interval '90 days')) or (p_action='revoke' and p_until is not null) then raise exception 'Invalid delegation request';end if;
 select * into strict route_row from hq_authority.route where department=p_department for update;
 if route_row.observed_at is null or route_row.observed_at<=now()-interval '5 minutes' then raise exception 'Staff directory unavailable';end if;
 select value into target_row from jsonb_array_elements(route_row.staff) where value->>'id'=p_target::text;
 select value into scope_row from jsonb_array_elements(target_row->'scopes') where value->>'scope'=p_scope;
 if target_row is null or scope_row is null or lower(target_row->>'email')=lower((select email from auth.users where id=viewer)) or scope_row->>'digest' is distinct from p_digest or (scope_row->>'active')::boolean is distinct from (p_action='revoke') then raise exception 'Exact current independent staff selection required';end if;
 if exists(select 1 from hq_authority.request q where q.department=p_department and q.target=p_target and q.scope=p_scope and not exists(select 1 from hq_authority.resolution z where z.request_id=q.id) and (q.expires_at>now() or exists(select 1 from hq_authority.application a where a.request_id=q.id))) then raise exception 'Unresolved request exists';end if;
 insert into hq_authority.request(id,department,target,target_email,assigned_at,scope,action,expected_digest,authority_ref,reason,valid_until,requested_by,requester_since,expires_at)
 values(p_id,p_department,p_target,target_row->>'email',(target_row->>'assigned_at')::timestamptz,p_scope,p_action,p_digest,btrim(p_reference),btrim(p_reason),p_until,viewer,since_at,now()+interval '48 hours');
 return p_id;
end $$;
create function public.hq_apply_authority(p_id uuid,p_action text) returns text language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare viewer uuid;q hq_authority.request;route_row hq_authority.route;target_row jsonb;scope_row jsonb;since_at timestamptz;packet jsonb;
begin
 if p_action is null or p_action not in ('apply','cancel') then raise exception 'Invalid action';end if;
 viewer:=hq_staff_access.require_role(case when p_action='apply' then 'tech_admin' else 'executive' end);
 select * into strict q from hq_authority.request where id=p_id;
 -- Worker and request processing lock route first.
 select * into strict route_row from hq_authority.route where department=q.department for update;
 select * into strict q from hq_authority.request where id=p_id for update;
 if exists(select 1 from hq_authority.resolution where request_id=p_id) or exists(select 1 from hq_authority.application where request_id=p_id) then raise exception 'Request already handled';end if;
 if p_action='cancel' then
 if q.requested_by<>viewer then raise insufficient_privilege;end if;
 insert into hq_authority.resolution(request_id,result,actor) values(p_id,'cancelled',viewer);return 'cancelled';end if;
 if q.requested_by=viewer or lower(q.target_email)=lower((select email from auth.users where id=viewer)) or q.expires_at<=now() or not hq_authority.current_staff(q.requested_by,'executive',q.requester_since) or route_row.observed_at is null or route_row.observed_at<=now()-interval '5 minutes' then raise exception 'Independent current authorization required';end if;
 select value into target_row from jsonb_array_elements(route_row.staff) where value->>'id'=q.target::text;
 select value into scope_row from jsonb_array_elements(target_row->'scopes') where value->>'scope'=q.scope;
 if target_row is null or scope_row is null or (target_row->>'assigned_at')::timestamptz is distinct from q.assigned_at or target_row->>'email' is distinct from q.target_email or scope_row->>'digest' is distinct from q.expected_digest or (scope_row->>'active')::boolean is distinct from (q.action='revoke') or (q.action='grant' and q.valid_until<=now()) then raise exception 'Staff or permission changed';end if;
 select created_at into strict since_at from public.staff_roles where user_id=viewer;
 packet:=jsonb_build_object('id',q.id,'target',q.target,'assigned_at',q.assigned_at,'scope',q.scope,'action',q.action,'expected_digest',q.expected_digest,'authority_ref',q.authority_ref,'valid_until',q.valid_until,'apply_by',least(q.expires_at,now()+interval '10 minutes'));
 insert into hq_authority.application(request_id,actor,actor_since,command,digest) values(q.id,viewer,since_at,packet,hq_authority.fingerprint(packet));
 return 'queued';
end $$;
create function hq_authority.accept_response(p_department text,p_project text,p_checked timestamptz,p_pending uuid,p_body jsonb) returns void language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare item jsonb;s jsonb;expected text[]:=hq_authority.scopes(p_department);seen uuid[]:='{}';keys text[];id_key uuid;receipt_data jsonb;app hq_authority.application;remote_time timestamptz;
begin
 if jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','staff','receipt']) or p_body-array['version','project','checked_at','staff','receipt']<>'{}'::jsonb or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project or (p_body->>'checked_at')::timestamptz is distinct from p_checked or p_checked<now()-interval '3 minutes' or jsonb_typeof(p_body->'staff') is distinct from 'array' or jsonb_array_length(p_body->'staff')>100 then raise exception 'Invalid department response';end if;
 for item in select value from jsonb_array_elements(p_body->'staff') loop
 if jsonb_typeof(item) is distinct from 'object' or not(item ?& array['id','email','assigned_at','scopes']) or item-array['id','email','assigned_at','scopes']<>'{}'::jsonb or length(coalesce(item->>'email','')) not between 3 and 254 or (item->>'assigned_at')::timestamptz is null or (item->>'assigned_at')::timestamptz>now()+interval '10 seconds' or jsonb_typeof(item->'scopes') is distinct from 'array' or jsonb_array_length(item->'scopes')<>cardinality(expected) then raise exception 'Invalid staff record';end if;
 id_key:=(item->>'id')::uuid;if id_key is null or id_key=any(seen) then raise exception 'Duplicate staff';end if;seen:=array_append(seen,id_key);keys:='{}';
 for s in select value from jsonb_array_elements(item->'scopes') loop
 if jsonb_typeof(s) is distinct from 'object' or not(s ?& array['scope','digest','active','valid_until']) or s-array['scope','digest','active','valid_until']<>'{}'::jsonb or s->>'scope' is null or not(s->>'scope'=any(expected)) or s->>'scope'=any(keys) or coalesce(s->>'digest','') !~ '^[a-f0-9]{64}$' or jsonb_typeof(s->'active') is distinct from 'boolean' or ((s->>'active')::boolean and (s->>'valid_until')::timestamptz is null) then raise exception 'Invalid permission record';end if;
 keys:=array_append(keys,s->>'scope');
 end loop;end loop;
 receipt_data:=p_body->'receipt';
 if p_pending is null then if receipt_data<>'null'::jsonb then raise exception 'Unexpected receipt';end if;
 else
 select * into strict app from hq_authority.application where request_id=p_pending;
 remote_time:=(receipt_data->>'recorded_at')::timestamptz;
 if jsonb_typeof(receipt_data) is distinct from 'object' or not(receipt_data ?& array['id','digest','result','recorded_at']) or receipt_data-array['id','digest','result','recorded_at']<>'{}'::jsonb or receipt_data->>'id' is distinct from p_pending::text or receipt_data->>'digest' is distinct from app.digest or receipt_data->>'result' is null or receipt_data->>'result' not in ('applied','rejected') or remote_time is null or remote_time<app.recorded_at or remote_time>now()+interval '10 seconds' then raise exception 'Invalid authority receipt';end if;
 insert into hq_authority.resolution(request_id,result,remote_at) values(p_pending,receipt_data->>'result',remote_time) on conflict(request_id) do nothing;
 end if;
 update hq_authority.route set staff=p_body->'staff',observed_at=p_checked where department=p_department;
end $$;
create function hq_authority.run_exchange() returns integer language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare j hq_authority.route;route_cfg hq_warehouse.transfer_route;reply net._http_response;app hq_authority.application;q hq_authority.request;packet jsonb;ts timestamptz;expiry bigint;message text;signature text;req bigint;handled integer:=0;pending_id uuid;
begin
 for j in select * from hq_authority.route where next_attempt<=now() order by next_attempt for update skip locked loop
 begin
 select * into strict route_cfg from hq_warehouse.transfer_route where dataset=j.dataset;
 if j.request_id is not null then
 select * into reply from net._http_response where id=j.request_id;
 if not found and now()<j.requested_at+interval '2 minutes' then continue;end if;
 if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>400000 then raise exception 'Department unavailable';end if;
 perform hq_authority.accept_response(j.department,route_cfg.project_ref,j.requested_at,j.pending,reply.content::jsonb);
 delete from net._http_response where id=j.request_id;
 update hq_authority.route set request_id=null,requested_at=null,pending=null,failures=0,next_attempt=now() where department=j.department;
 handled:=handled+1;continue;
 end if;
 pending_id:=null;
 select a.* into app from hq_authority.application a join hq_authority.request x on x.id=a.request_id where x.department=j.department and not exists(select 1 from hq_authority.resolution z where z.request_id=a.request_id) order by a.recorded_at limit 1;
 if found then
 select * into strict q from hq_authority.request where id=app.request_id;
 if app.first_sent_at is null and (not hq_authority.current_staff(q.requested_by,'executive',q.requester_since) or not hq_authority.current_staff(app.actor,'tech_admin',app.actor_since) or (app.command->>'apply_by')::timestamptz<=now()) then
 insert into hq_authority.resolution(request_id,result) values(app.request_id,'rejected');
 else
 pending_id:=app.request_id;update hq_authority.application set first_sent_at=coalesce(first_sent_at,clock_timestamp()) where request_id=pending_id;
 end if;end if;
 ts:=clock_timestamp();packet:=jsonb_build_object('checked_at',ts,'command',case when pending_id is null then null else app.command end);
 expiry:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;
 message:=concat_ws('|','loxada-authority-v1',route_cfg.project_ref,hq_authority.fingerprint(packet),expiry);
 select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=route_cfg.signing_secret;
 req:=net.http_post(url=>'https://'||route_cfg.project_ref||'.supabase.co/rest/v1/rpc/department_authority_exchange',headers=>jsonb_build_object('Content-Type','application/json','apikey',route_cfg.public_api_key),body=>jsonb_build_object('p_project',route_cfg.project_ref,'p_payload',packet,'p_expires',expiry,'p_signature',signature),timeout_milliseconds=>15000);
 update hq_authority.route set request_id=req,requested_at=ts,pending=pending_id,next_attempt=now()+interval '30 seconds' where department=j.department;handled:=handled+1;
 exception when others then
 if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
 update hq_authority.route set request_id=null,requested_at=null,pending=null,failures=least(failures+1,1000000),next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where department=j.department;
 end;
 end loop;return handled;
end $$;
revoke all on all functions in schema hq_authority from public,anon,authenticated,service_role;
revoke all on function public.hq_authority_workspace(),public.hq_request_authority(uuid,text,uuid,text,text,text,text,text,timestamptz),public.hq_apply_authority(uuid,text) from public,anon,authenticated,service_role;
grant execute on function public.hq_authority_workspace(),public.hq_request_authority(uuid,text,uuid,text,text,text,text,text,timestamptz),public.hq_apply_authority(uuid,text) to authenticated;
select cron.schedule('hq-staff-authority-exchange','* * * * *','select hq_authority.run_exchange()');
