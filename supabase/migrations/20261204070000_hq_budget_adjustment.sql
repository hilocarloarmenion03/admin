-- Extend the existing signed response compatibly before updating department receivers.
alter table hq_owner_finance.route add column budgets jsonb;
alter table hq_owner_finance.command drop constraint command_kind_check;
alter table hq_owner_finance.command add constraint command_kind_check check(kind in ('budget','decision','budget_adjustment'));
create function hq_owner_finance.accept_budgets(p_department text,p_budgets jsonb) returns void language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare entry jsonb;body jsonb;key_id uuid;seen uuid[]:='{}';cap bigint;reserved bigint;pending_count integer;until_at timestamptz;
begin
 if p_budgets is null then update hq_owner_finance.route set budgets=null where department=p_department;return;end if;
 if jsonb_typeof(p_budgets) is distinct from 'array' or jsonb_array_length(p_budgets)>100 then raise exception 'Invalid budget directory';end if;
 for entry in select value from jsonb_array_elements(p_budgets) loop
 body:=entry->'packet';key_id:=(body->>'id')::uuid;cap:=(body->>'ceiling')::bigint;reserved:=(body->>'reserved')::bigint;pending_count:=(body->>'open_count')::integer;until_at:=(body->>'valid_until')::timestamptz;
 if jsonb_typeof(entry) is distinct from 'object' or not(entry ?& array['digest','packet']) or entry-array['digest','packet']<>'{}'::jsonb or jsonb_typeof(body) is distinct from 'object' or not(body ?& array['id','label','related_ref','ceiling','reserved','open_count','valid_until','revoked','revision']) or body-array['id','label','related_ref','ceiling','reserved','open_count','valid_until','revoked','revision']<>'{}'::jsonb or key_id is null or key_id=any(seen) or cap is null or cap not between 1 and 100000000000 or reserved is null or reserved not between 0 and cap or pending_count is null or pending_count<0 or until_at is null or not isfinite(until_at) or length(coalesce(body->>'label','')) not between 1 and 160 or length(coalesce(body->>'related_ref','')) not between 1 and 200 or jsonb_typeof(body->'revoked') is distinct from 'boolean' or (body->>'revision')::integer is null or (body->>'revision')::integer<0 or entry->>'digest' is distinct from hq_owner_finance.digest(body) then raise exception 'Invalid budget snapshot';end if;
 -- Only HQ-originated, acknowledged initial budgets can enter this directory.
 if not exists(select 1 from hq_owner_finance.command c join hq_owner_finance.receipt z on z.command_id=c.id where c.id=key_id and c.department=p_department and c.kind='budget' and z.result='applied' and c.packet->>'related_ref'=body->>'related_ref' and c.packet->>'label'=body->>'label') then raise exception 'Unrecognized budget';end if;
 seen:=array_append(seen,key_id);
 end loop;
 update hq_owner_finance.route set budgets=p_budgets where department=p_department;
end $$;
CREATE OR REPLACE FUNCTION hq_owner_finance.accept_response(p_department text, p_project text, p_checked timestamp with time zone, p_pending uuid, p_body jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
 SET "TimeZone" TO 'UTC'
AS $function$
declare entry jsonb;body jsonb;review_row jsonb;seen uuid[]:='{}';k uuid;receipt_data jsonb;cmd hq_owner_finance.command;remote_time timestamptz;review_kinds text[];
begin
 if jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','receipt','cases']) or p_body-array['version','project','checked_at','receipt','cases','budgets']<>'{}'::jsonb or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project or (p_body->>'checked_at')::timestamptz is distinct from p_checked or p_checked<now()-interval '3 minutes' or jsonb_typeof(p_body->'cases') is distinct from 'array' or jsonb_array_length(p_body->'cases')>50 then raise exception 'Invalid financial response';end if;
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
 update hq_owner_finance.route set cases=p_body->'cases',observed_at=p_checked where department=p_department;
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
 return jsonb_build_object('routes',(select jsonb_agg(jsonb_build_object('department',r.department,'fresh',coalesce(r.observed_at>now()-interval '5 minutes',false),'observed_at',r.observed_at,'budgets',case when r.observed_at>now()-interval '5 minutes' then r.budgets else null end,'cases',case when r.observed_at>now()-interval '5 minutes' then r.cases else '[]'::jsonb end) order by r.department) from hq_owner_finance.route r),'history',(select coalesce(jsonb_agg(jsonb_build_object('id',c.id,'department',c.department,'kind',c.kind,'packet',c.packet-'owner_email_digest','source_packet',c.source_packet,'recorded_at',c.recorded_at,'state',coalesce(z.result,'awaiting_department'),'remote_at',z.remote_at) order by c.recorded_at desc),'[]'::jsonb) from (select * from hq_owner_finance.command order by recorded_at desc limit 100)c left join hq_owner_finance.receipt z on z.command_id=c.id));
end $function$;
create function public.hq_owner_adjust_budget(p_id uuid,p_department text,p_budget uuid,p_digest text,p_ceiling bigint,p_until timestamptz,p_reference text) returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare actor_id uuid:=auth.uid();m jsonb;r hq_owner_finance.route;entry jsonb;body jsonb;packet jsonb;
begin
 m:=hq_owner_finance.current_mandate(actor_id);if m is null then raise insufficient_privilege;end if;
 if p_id is null or p_budget is null or coalesce(p_digest,'') !~ '^[a-f0-9]{64}$' or p_ceiling is null or p_ceiling not between 1 and 100000000000 or p_until is null or p_until<=now()+interval '10 minutes' or p_until>now()+interval '90 days' or p_until>(m->>'valid_until')::timestamptz or length(btrim(coalesce(p_reference,''))) not between 1 and 200 then raise exception 'Invalid budget adjustment';end if;
 select * into strict r from hq_owner_finance.route where department=p_department for update;
 if r.observed_at is null or r.observed_at<=now()-interval '5 minutes' or r.budgets is null then raise exception 'Current budget directory unavailable';end if;
 select value into entry from jsonb_array_elements(r.budgets) where value->'packet'->>'id'=p_budget::text;body:=entry->'packet';
 if body is null or entry->>'digest' is distinct from p_digest or hq_owner_finance.digest(body) is distinct from p_digest or (body->>'revoked')::boolean or (body->>'open_count')::int<>0 or p_ceiling<(body->>'reserved')::bigint or (p_ceiling=(body->>'ceiling')::bigint and p_until=(body->>'valid_until')::timestamptz) then raise exception 'Exact current budget without open unsigned commitments required';end if;
 if exists(select 1 from hq_owner_finance.command c where c.department=p_department and c.kind='budget_adjustment' and c.packet->>'budget_id'=p_budget::text and not exists(select 1 from hq_owner_finance.receipt z where z.command_id=c.id)) then raise exception 'Adjustment awaiting receipt';end if;
 packet:=jsonb_build_object('id',p_id,'kind','budget_adjustment','budget_id',p_budget,'expected_digest',p_digest,'ceiling',p_ceiling,'valid_until',p_until,'owner_id',actor_id,'owner_ref',m->>'identity_ref','decision_ref',btrim(p_reference),'apply_by',least(now()+interval '10 minutes',(m->>'valid_until')::timestamptz));
 insert into hq_owner_finance.command(id,department,kind,owner_id,mandate_digest,packet,digest,source_packet) values(p_id,p_department,'budget_adjustment',actor_id,hq_owner_finance.digest(m),packet,hq_owner_finance.digest(packet),body);
 return p_id;
end $$;
revoke all on function hq_owner_finance.accept_budgets(text,jsonb) from public,anon,authenticated,service_role;
revoke all on function public.hq_owner_adjust_budget(uuid,text,uuid,text,bigint,timestamptz,text) from public,anon,authenticated,service_role;
grant execute on function public.hq_owner_adjust_budget(uuid,text,uuid,text,bigint,timestamptz,text) to authenticated;
