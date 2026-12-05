-- Slice 13F-C: track confirmed outcomes independently of decision delivery.
alter table hq_owner_finance.refund_route add column outcome_checks uuid[] not null default '{}';
create table hq_owner_finance.refund_outcome(
 command_id uuid primary key references hq_owner_finance.refund_command,
 status text not null check(status in ('not_claimed','dispatch_claimed','provider_confirmed')),
 admitted_at timestamptz,confirmed_at timestamptz,receipt_digest text,
 checked_at timestamptz not null
);
alter table hq_owner_finance.refund_outcome enable row level security;
revoke all on hq_owner_finance.refund_outcome from public,anon,authenticated,service_role;

create function hq_owner_finance.accept_refund_outcomes(p_department text,p_checked timestamptz,p_checks uuid[],p_rows jsonb)
returns void language plpgsql set search_path='' set timezone='UTC' as $$
declare v jsonb;k uuid;seen uuid[]:='{}';cmd hq_owner_finance.refund_command;
 previous hq_owner_finance.refund_outcome;status_value text;admitted timestamptz;confirmed timestamptz;fp text;
begin
 if cardinality(p_checks)=0 then
 if p_rows is not null then raise exception 'Unexpected outcomes';end if;
 return;end if;
 if jsonb_typeof(p_rows) is distinct from 'array' or jsonb_array_length(p_rows)<>cardinality(p_checks) or cardinality(p_checks)>20 then raise exception 'Incomplete refund outcomes';end if;
 for v in select value from jsonb_array_elements(p_rows) loop
 if jsonb_typeof(v) is distinct from 'object' or not(v ?& array['id','decision_digest','status','admitted_at','confirmed_at','receipt_digest'])
 or v-array['id','decision_digest','status','admitted_at','confirmed_at','receipt_digest']<>'{}'::jsonb then raise exception 'Invalid refund outcome';end if;
 k:=(v->>'id')::uuid;status_value:=v->>'status';admitted:=(v->>'admitted_at')::timestamptz;confirmed:=(v->>'confirmed_at')::timestamptz;fp:=v->>'receipt_digest';
 if k is null or not(k=any(p_checks)) or k=any(seen) or coalesce(status_value,'') not in ('not_claimed','dispatch_claimed','provider_confirmed') then raise exception 'Invalid outcome identity';end if;
 seen:=array_append(seen,k);
 select * into strict cmd from hq_owner_finance.refund_command where id=k and department=p_department and packet->'approved'='true'::jsonb;
 if not exists(select 1 from hq_owner_finance.refund_receipt z where z.command_id=k and z.result='applied')
 or cmd.digest is distinct from v->>'decision_digest' then raise exception 'Outcome decision mismatch';end if;
 if (status_value='not_claimed' and (admitted is not null or confirmed is not null or fp is not null))
 or (status_value in ('dispatch_claimed','provider_confirmed') and (admitted is null or not isfinite(admitted) or admitted<cmd.recorded_at or admitted>=(cmd.packet->>'valid_until')::timestamptz or admitted>clock_timestamp()+interval '10 seconds'))
 or (status_value='dispatch_claimed' and (confirmed is not null or fp is not null))
 or (status_value='provider_confirmed' and (confirmed is null or not isfinite(confirmed) or confirmed<admitted or confirmed>clock_timestamp()+interval '10 seconds' or coalesce(fp,'') !~ '^[a-f0-9]{64}$'))
 then raise exception 'Invalid outcome evidence';end if;
 select * into previous from hq_owner_finance.refund_outcome where command_id=k for update;
 if found then
 if p_checked<previous.checked_at
 or (previous.status='provider_confirmed' and (previous.status,previous.admitted_at,previous.confirmed_at,previous.receipt_digest) is distinct from (status_value,admitted,confirmed,fp))
 or (previous.status='dispatch_claimed' and (status_value='not_claimed' or admitted is distinct from previous.admitted_at))
 then raise exception 'Conflicting or regressed outcome';end if;
 end if;
 insert into hq_owner_finance.refund_outcome values(k,status_value,admitted,confirmed,fp,p_checked)
 on conflict(command_id) do update set status=excluded.status,admitted_at=excluded.admitted_at,confirmed_at=excluded.confirmed_at,receipt_digest=excluded.receipt_digest,checked_at=excluded.checked_at;
 end loop;
end $$;
revoke all on function hq_owner_finance.accept_refund_outcomes(text,timestamptz,uuid[],jsonb) from public,anon,authenticated,service_role;
create or replace function hq_owner_finance.accept_refund_response(p_department text,p_project text,p_checked timestamptz,p_pending uuid,p_body jsonb)
returns void language plpgsql set search_path='' set timezone='UTC' as $$
declare r hq_owner_finance.refund_route; cfg hq_warehouse.transfer_route;
 entry jsonb; seen uuid[]:='{}'; k uuid; receipt_data jsonb; cmd hq_owner_finance.refund_command;
 prior hq_owner_finance.refund_receipt; remote_time timestamptz;
begin
 select * into strict r from hq_owner_finance.refund_route where department=p_department for update;
 select t.* into strict cfg from hq_owner_finance.route b join hq_warehouse.transfer_route t on t.dataset=b.dataset where b.department=p_department;
 if not r.enabled or p_project is distinct from cfg.project_ref
 or p_checked is null or not isfinite(p_checked) or p_checked<now()-interval '3 minutes' or p_checked>now()+interval '10 seconds'
 or r.requested_at is distinct from p_checked or r.pending is distinct from p_pending or r.request_id is null
 or jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','receipt','refunds'])
 or p_body-array['version','project','checked_at','receipt','refunds','outcomes']<>'{}'::jsonb
 or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project
 or (p_body->>'checked_at')::timestamptz is distinct from p_checked then raise exception 'Invalid refund response';end if;
 if p_body->'refunds'<>'null'::jsonb then
 if jsonb_typeof(p_body->'refunds') is distinct from 'array' or jsonb_array_length(p_body->'refunds')>50 then raise exception 'Invalid refund directory';end if;
 for entry in select value from jsonb_array_elements(p_body->'refunds') loop
 if not hq_owner_finance.valid_refund_packet(p_department,entry,p_checked) then raise exception 'Invalid refund packet';end if;
 k:=(entry->>'id')::uuid;
 if k=any(seen) then raise exception 'Duplicate refund packet';end if;seen:=array_append(seen,k);
 end loop;end if;
 receipt_data:=p_body->'receipt';
 if p_pending is null then
 if receipt_data is distinct from 'null'::jsonb then raise exception 'Unexpected refund receipt';end if;
 else
 select * into strict cmd from hq_owner_finance.refund_command where id=p_pending and department=p_department;
 remote_time:=(receipt_data->>'recorded_at')::timestamptz;
 if jsonb_typeof(receipt_data) is distinct from 'object' or not(receipt_data ?& array['id','digest','result','recorded_at'])
 or receipt_data-array['id','digest','result','recorded_at']<>'{}'::jsonb or receipt_data->>'id' is distinct from p_pending::text
 or receipt_data->>'digest' is distinct from cmd.digest or coalesce(receipt_data->>'result','') not in ('applied','rejected')
 or remote_time is null or not isfinite(remote_time) or remote_time<cmd.recorded_at or remote_time>clock_timestamp()+interval '10 seconds'
 then raise exception 'Invalid refund receipt';end if;
 select * into prior from hq_owner_finance.refund_receipt where command_id=p_pending;
 if found then
 if (prior.result,prior.remote_at) is distinct from (receipt_data->>'result',remote_time) then raise exception 'Conflicting refund receipt';end if;
 else insert into hq_owner_finance.refund_receipt(command_id,result,remote_at) values(p_pending,receipt_data->>'result',remote_time);end if;
 end if;
 perform hq_owner_finance.accept_refund_outcomes(p_department,p_checked,r.outcome_checks,p_body->'outcomes');
 update hq_owner_finance.refund_route set directory=case when p_body->'refunds'='null'::jsonb then null else p_body->'refunds' end,observed_at=p_checked where department=p_department;
end $$;
create or replace function hq_owner_finance.run_refund_exchange()
returns integer language plpgsql set search_path='' set timezone='UTC' as $$
declare j hq_owner_finance.refund_route;cfg hq_warehouse.transfer_route;reply net._http_response;
 cmd hq_owner_finance.refund_command;packet jsonb;ts timestamptz;expiry bigint;message text;signature text;
 req bigint;pending_id uuid;checks uuid[];handled integer:=0;
begin
 for j in select * from hq_owner_finance.refund_route where enabled and next_attempt<=now() order by next_attempt for update skip locked loop
 begin
 select t.* into strict cfg from hq_owner_finance.route b join hq_warehouse.transfer_route t on t.dataset=b.dataset where b.department=j.department;
 if j.request_id is not null then
 select * into reply from net._http_response where id=j.request_id;
 if not found and now()<j.requested_at+interval '2 minutes' then continue;end if;
 if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>400000 then raise exception 'Department unavailable';end if;
 perform hq_owner_finance.accept_refund_response(j.department,cfg.project_ref,j.requested_at,j.pending,reply.content::jsonb);
 delete from net._http_response where id=j.request_id;
 update hq_owner_finance.refund_route set request_id=null,requested_at=null,pending=null,outcome_checks='{}'::uuid[],failures=0,next_attempt=now() where department=j.department;
 handled:=handled+1;continue;end if;
 pending_id:=null;
 select c.* into cmd from hq_owner_finance.refund_command c where c.department=j.department
 and not exists(select 1 from hq_owner_finance.refund_receipt z where z.command_id=c.id) order by c.recorded_at,c.id limit 1;
 if found then
 if cmd.first_sent_at is null and (hq_owner_finance.digest(hq_owner_finance.current_mandate(cmd.owner_id)) is distinct from cmd.mandate_digest
 or (cmd.packet->>'apply_by')::timestamptz<=clock_timestamp()) then
 insert into hq_owner_finance.refund_receipt(command_id,result) values(cmd.id,'rejected');
 else pending_id:=cmd.id;update hq_owner_finance.refund_command set first_sent_at=coalesce(first_sent_at,clock_timestamp()) where id=pending_id;end if;end if;
 ts:=clock_timestamp();packet:=jsonb_build_object('version',1,'checked_at',ts,'command',case when pending_id is null then null else cmd.packet end);
 select coalesce(array_agg(v.id),'{}'::uuid[]) into checks from (
 select c.id from hq_owner_finance.refund_command c join hq_owner_finance.refund_receipt z on z.command_id=c.id
 left join hq_owner_finance.refund_outcome o on o.command_id=c.id
 where c.department=j.department and c.packet->'approved'='true'::jsonb and z.result='applied'
 and o.status is distinct from 'provider_confirmed'
 order by o.checked_at nulls first,c.recorded_at,c.id limit 20)v;
 if cardinality(checks)>0 then packet:=packet||jsonb_build_object('refund_checks',to_jsonb(checks));end if;
 expiry:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;
 message:=concat_ws('|','loxada-owner-refund-v1',cfg.project_ref,hq_owner_finance.digest(packet),expiry);
 select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=cfg.signing_secret;
 req:=net.http_post(url=>'https://'||cfg.project_ref||'.supabase.co/rest/v1/rpc/department_refund_owner_exchange',
 headers=>jsonb_build_object('Content-Type','application/json','apikey',cfg.public_api_key),
 body=>jsonb_build_object('p_project',cfg.project_ref,'p_payload',packet,'p_expires',expiry,'p_signature',signature),timeout_milliseconds=>15000);
 update hq_owner_finance.refund_route set request_id=req,requested_at=ts,pending=pending_id,outcome_checks=checks,next_attempt=now()+interval '30 seconds' where department=j.department;
 handled:=handled+1;
 exception when others then
 if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
 update hq_owner_finance.refund_route set request_id=null,requested_at=null,pending=null,outcome_checks='{}'::uuid[],failures=least(failures+1,1000000),
 next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where department=j.department;
 end;end loop;return handled;
end $$;
create or replace function public.hq_owner_refund_workspace()
returns jsonb language plpgsql stable security definer set search_path='' set timezone='UTC' as $$
begin
 if hq_owner_finance.current_mandate(auth.uid()) is null then raise insufficient_privilege;end if;
 return jsonb_build_object('routes',(select coalesce(jsonb_agg(jsonb_build_object('department',r.department,'enabled',r.enabled,
 'observed_at',r.observed_at,'fresh',coalesce(r.enabled and r.observed_at>now()-interval '5 minutes',false),
 'refunds',case when r.enabled and r.observed_at>now()-interval '5 minutes' then r.directory else null end) order by r.department),'[]'::jsonb)
 from hq_owner_finance.refund_route r),
 'history',(select coalesce(jsonb_agg(jsonb_build_object('id',c.id,'proposal_id',c.proposal_id,'department',c.department,
 'amount_centavos',c.packet->>'amount_centavos','approved',c.packet->'approved','valid_until',c.packet->>'valid_until',
 'reason',c.source_packet->>'reason','decision_ref',c.decision_ref,'evidence_review_ref',c.evidence_review_ref,
 'recorded_at',c.recorded_at,'state',coalesce(z.result,'awaiting_department'),'remote_at',z.remote_at,'outcome',o.status,'outcome_checked_at',o.checked_at,'admitted_at',o.admitted_at,'confirmed_at',o.confirmed_at) order by c.recorded_at desc,c.id),'[]'::jsonb)
 from (select * from hq_owner_finance.refund_command order by recorded_at desc,id limit 100)c
 left join hq_owner_finance.refund_receipt z on z.command_id=c.id left join hq_owner_finance.refund_outcome o on o.command_id=c.id));
end $$;
