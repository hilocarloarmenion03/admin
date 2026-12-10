-- Slice 8F: final resolution receipt, separate from decision delivery and financial execution.
alter table hq_owner_finance.route add column closure_checks uuid[] not null default '{}'::uuid[] check(cardinality(closure_checks)<=20);
create table hq_owner_finance.closure_observation(
 command_id uuid primary key references hq_owner_finance.command(id),
 last_checked timestamptz not null,
 outcome text check(outcome in ('closed','abandoned')),
 resolved_at timestamptz,
 resolution_digest text check(resolution_digest ~ '^[a-f0-9]{64}$'),
 check((outcome is null and resolved_at is null and resolution_digest is null) or (outcome is not null and resolved_at is not null and resolution_digest is not null))
);
alter table hq_owner_finance.closure_observation enable row level security;
revoke all on hq_owner_finance.closure_observation from public,anon,authenticated,service_role;
create function hq_owner_finance.accept_closure_outcomes(p_department text,p_checked timestamptz,p_rows jsonb) returns void
language plpgsql set search_path='' set timezone='UTC' as $$
declare checks uuid[];seen uuid[]:='{}';e jsonb;k uuid;c hq_owner_finance.command;z hq_owner_finance.receipt;t timestamptz;outcome_name text;
begin
 select closure_checks into strict checks from hq_owner_finance.route where department=p_department;
 if cardinality(checks)=0 then
 if p_rows is not null and p_rows is distinct from '[]'::jsonb then raise exception 'Unexpected closure outcomes';end if;
 return;end if;
 if p_department not in ('manga','merch') or jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows)>cardinality(checks) then raise exception 'Invalid closure outcomes';end if;
 for e in select value from jsonb_array_elements(p_rows) loop
 if jsonb_typeof(e) is distinct from 'object' or not(e ?& array['command_id','command_digest','proposal_id','submission_digest','outcome','resolved_at','resolution_digest']) or e-array['command_id','command_digest','proposal_id','submission_digest','outcome','resolved_at','resolution_digest']<>'{}'::jsonb then raise exception 'Invalid closure record';end if;
 k:=(e->>'command_id')::uuid;t:=(e->>'resolved_at')::timestamptz;outcome_name:=e->>'outcome';
 if k is null or not(k=any(checks)) or k=any(seen) then raise exception 'Unexpected or repeated closure record';end if;
 select * into strict c from hq_owner_finance.command where id=k and department=p_department and kind='short_close' and packet->'approved'='true'::jsonb;
 select * into strict z from hq_owner_finance.receipt where command_id=k and result='applied';
 if e->>'command_digest' is distinct from c.digest or e->>'proposal_id' is distinct from c.packet->>'proposal_id' or e->>'submission_digest' is distinct from c.packet->>'submission_digest' or coalesce(e->>'resolution_digest','') !~ '^[a-f0-9]{64}$' or t is null or not isfinite(t) or z.remote_at is null or t<z.remote_at or t>now()+interval '10 seconds' or outcome_name is null or outcome_name not in ('closed','abandoned') or (outcome_name='closed' and t>=(c.packet->>'valid_until')::timestamptz) or (outcome_name='abandoned' and t<(c.packet->>'valid_until')::timestamptz) then raise exception 'Closure does not match exact authorization';end if;
 if exists(select 1 from hq_owner_finance.closure_observation o where o.command_id=k and o.outcome is not null and (o.outcome is distinct from outcome_name or o.resolved_at is distinct from t or o.resolution_digest is distinct from e->>'resolution_digest')) then raise exception 'Conflicting final closure receipt';end if;
 insert into hq_owner_finance.closure_observation(command_id,last_checked,outcome,resolved_at,resolution_digest) values(k,p_checked,outcome_name,t,e->>'resolution_digest') on conflict(command_id) do update set last_checked=greatest(hq_owner_finance.closure_observation.last_checked,excluded.last_checked),outcome=excluded.outcome,resolved_at=excluded.resolved_at,resolution_digest=excluded.resolution_digest where hq_owner_finance.closure_observation.outcome is null;
 seen:=array_append(seen,k);
 end loop;
 insert into hq_owner_finance.closure_observation(command_id,last_checked) select v,p_checked from unnest(checks) v where not(v=any(seen))
 on conflict(command_id) do update set last_checked=greatest(hq_owner_finance.closure_observation.last_checked,excluded.last_checked) where hq_owner_finance.closure_observation.outcome is null;
end $$;
revoke all on function hq_owner_finance.accept_closure_outcomes(text,timestamptz,jsonb) from public,anon,authenticated,service_role;
CREATE OR REPLACE FUNCTION hq_owner_finance.accept_response(p_department text, p_project text, p_checked timestamp with time zone, p_pending uuid, p_body jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
 SET "TimeZone" TO 'UTC'
AS $function$
declare entry jsonb;body jsonb;review_row jsonb;seen uuid[]:='{}';k uuid;receipt_data jsonb;cmd hq_owner_finance.command;remote_time timestamptz;review_kinds text[];
begin
 if jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','receipt','cases']) or p_body-array['version','project','checked_at','receipt','cases','budgets','short_closes','closure_outcomes']<>'{}'::jsonb or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project or (p_body->>'checked_at')::timestamptz is distinct from p_checked or p_checked<now()-interval '3 minutes' or jsonb_typeof(p_body->'cases') is distinct from 'array' or jsonb_array_length(p_body->'cases')>50 then raise exception 'Invalid financial response';end if;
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
 perform hq_owner_finance.accept_budgets(p_department,p_body->'budgets');
 perform hq_owner_finance.accept_short_closes(p_department,p_body->'short_closes');
 perform hq_owner_finance.accept_closure_outcomes(p_department,p_checked,p_body->'closure_outcomes');
 update hq_owner_finance.route set cases=p_body->'cases',observed_at=p_checked where department=p_department;
end $function$;
CREATE OR REPLACE FUNCTION hq_owner_finance.run_exchange()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
 SET "TimeZone" TO 'UTC'
AS $function$
declare j hq_owner_finance.route;cfg hq_warehouse.transfer_route;reply net._http_response;cmd hq_owner_finance.command;packet jsonb;ts timestamptz;expiry bigint;message text;signature text;req bigint;pending_id uuid;checks uuid[];handled integer:=0;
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
 update hq_owner_finance.route set request_id=null,requested_at=null,pending=null,closure_checks='{}'::uuid[],failures=0,next_attempt=now() where department=j.department;handled:=handled+1;continue;end if;
 pending_id:=null;
 select c.* into cmd from hq_owner_finance.command c where c.department=j.department and not exists(select 1 from hq_owner_finance.receipt z where z.command_id=c.id) order by c.recorded_at limit 1;
 if found then
 if cmd.first_sent_at is null and (hq_owner_finance.digest(hq_owner_finance.current_mandate(cmd.owner_id)) is distinct from cmd.mandate_digest or (cmd.packet->>'apply_by')::timestamptz<=now()) then insert into hq_owner_finance.receipt(command_id,result) values(cmd.id,'rejected');
 else pending_id:=cmd.id;update hq_owner_finance.command set first_sent_at=coalesce(first_sent_at,clock_timestamp()) where id=pending_id;end if;end if;
 ts:=clock_timestamp();packet:=jsonb_build_object('checked_at',ts,'command',case when pending_id is null then null else cmd.packet end);
 if j.department in ('manga','merch') then
 select coalesce(array_agg(x.id),'{}'::uuid[]) into checks from (
 select c.id from hq_owner_finance.command c join hq_owner_finance.receipt z on z.command_id=c.id
 left join hq_owner_finance.closure_observation o on o.command_id=c.id
 where c.department=j.department and c.kind='short_close' and c.packet->'approved'='true'::jsonb and z.result='applied' and o.outcome is null
 order by o.last_checked nulls first,c.recorded_at,c.id limit 20)x;
 else checks:='{}'::uuid[];end if;
 if cardinality(checks)>0 then packet:=packet||jsonb_build_object('closure_checks',to_jsonb(checks));end if;
 expiry:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;message:=concat_ws('|','loxada-owner-finance-v1',cfg.project_ref,hq_owner_finance.digest(packet),expiry);
 select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=cfg.signing_secret;
 req:=net.http_post(url=>'https://'||cfg.project_ref||'.supabase.co/rest/v1/rpc/department_owner_exchange',headers=>jsonb_build_object('Content-Type','application/json','apikey',cfg.public_api_key),body=>jsonb_build_object('p_project',cfg.project_ref,'p_payload',packet,'p_expires',expiry,'p_signature',signature),timeout_milliseconds=>15000);
 update hq_owner_finance.route set request_id=req,requested_at=ts,pending=pending_id,closure_checks=checks,next_attempt=now()+interval '30 seconds' where department=j.department;handled:=handled+1;
 exception when others then
 if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
 update hq_owner_finance.route set request_id=null,requested_at=null,pending=null,closure_checks='{}'::uuid[],failures=least(failures+1,1000000),next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where department=j.department;
 end;end loop;return handled;
end $function$;
CREATE OR REPLACE FUNCTION public.hq_owner_workspace()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
 SET "TimeZone" TO 'UTC'
AS $function$
declare actor_id uuid:=auth.uid();begin
 if hq_owner_finance.current_mandate(actor_id) is null then raise insufficient_privilege;end if;
 return jsonb_build_object('routes',(select jsonb_agg(jsonb_build_object('department',r.department,'fresh',coalesce(r.observed_at>now()-interval '5 minutes',false),'observed_at',r.observed_at,'short_closes',case when r.observed_at>now()-interval '5 minutes' then r.short_closes else null end,'budgets',case when r.observed_at>now()-interval '5 minutes' then r.budgets else null end,'cases',case when r.observed_at>now()-interval '5 minutes' then r.cases else '[]'::jsonb end) order by r.department) from hq_owner_finance.route r),'history',(select coalesce(jsonb_agg(jsonb_build_object('id',c.id,'department',c.department,'kind',c.kind,'packet',c.packet-'owner_email_digest','source_packet',c.source_packet,'recorded_at',c.recorded_at,'state',coalesce(z.result,'awaiting_department'),'remote_at',z.remote_at,'closure_outcome',o.outcome,'closure_resolved_at',o.resolved_at,'closure_checked_at',o.last_checked,'closure_resolution_digest',o.resolution_digest) order by c.recorded_at desc),'[]'::jsonb) from (select * from hq_owner_finance.command order by recorded_at desc limit 100)c left join hq_owner_finance.receipt z on z.command_id=c.id left join hq_owner_finance.closure_observation o on o.command_id=c.id));
end $function$;
