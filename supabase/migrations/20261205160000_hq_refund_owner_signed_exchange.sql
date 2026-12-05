-- Slice 13F-B: HQ exceptional refund lane. Reuse existing verified Owner mandate,
-- existing fixed department route and Vault signing key, separate signature domain.
-- Disabled by default. No scheduler activation, refund execution or spending grant.
create table hq_owner_finance.refund_route(
 department text primary key references hq_owner_finance.route(department),
 enabled boolean not null default false, directory jsonb,
 observed_at timestamptz, request_id bigint, requested_at timestamptz, pending uuid,
 failures integer not null default 0, next_attempt timestamptz not null default now(),
 check((request_id is null)=(requested_at is null)),
 check(directory is null or jsonb_typeof(directory)='array')
);
insert into hq_owner_finance.refund_route(department) select department from hq_owner_finance.route;
create table hq_owner_finance.refund_command(
 id uuid primary key, department text not null references hq_owner_finance.refund_route,
 proposal_id uuid not null, owner_id uuid not null, mandate_digest text not null,
 packet jsonb not null, digest text not null, source_packet jsonb not null,
 decision_ref text not null check(length(btrim(decision_ref)) between 1 and 200),
 evidence_review_ref text not null check(length(btrim(evidence_review_ref)) between 1 and 200),
 recorded_at timestamptz not null, first_sent_at timestamptz
);
create index refund_command_proposal on hq_owner_finance.refund_command(department,proposal_id);
create table hq_owner_finance.refund_receipt(
 command_id uuid primary key references hq_owner_finance.refund_command,
 result text not null check(result in ('applied','rejected')),
 remote_at timestamptz, recorded_at timestamptz not null default clock_timestamp()
);
alter table hq_owner_finance.refund_route enable row level security;
alter table hq_owner_finance.refund_command enable row level security;
alter table hq_owner_finance.refund_receipt enable row level security;
revoke all on hq_owner_finance.refund_route,hq_owner_finance.refund_command,hq_owner_finance.refund_receipt from public,anon,authenticated,service_role;

-- Strict response from the configured fixed HTTPS project. Null directory means
-- unavailable/overflow, not an empty verified queue. No arbitrary browser writes.
create function hq_owner_finance.accept_refund_response(p_department text,p_project text,p_checked timestamptz,p_pending uuid,p_body jsonb)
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
 or p_body-array['version','project','checked_at','receipt','refunds']<>'{}'::jsonb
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
 update hq_owner_finance.refund_route set directory=case when p_body->'refunds'='null'::jsonb then null else p_body->'refunds' end,observed_at=p_checked where department=p_department;
end $$;

create function public.hq_owner_decide_refund(p_id uuid,p_department text,p_proposal uuid,p_digest text,p_approved boolean,p_reference text,p_evidence_review text)
returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare actor uuid:=auth.uid();m jsonb;r hq_owner_finance.refund_route;entry jsonb;source jsonb;body jsonb;
 own_hash text; stamp timestamptz:=clock_timestamp();until_at timestamptz;
begin
 m:=hq_owner_finance.current_mandate(actor);if m is null then raise insufficient_privilege;end if;
 if p_id is null or p_proposal is null or p_department not in ('manga','anime','merch') or p_approved is null
 or coalesce(p_digest,'') !~ '^[a-f0-9]{64}$' or length(btrim(coalesce(p_reference,''))) not between 1 and 200
 or length(btrim(coalesce(p_evidence_review,''))) not between 1 and 200 then raise exception 'Exact decision and verified evidence reference required';end if;
 select * into strict r from hq_owner_finance.refund_route where department=p_department for update;
 if not r.enabled or r.observed_at is null or r.observed_at<=stamp-interval '5 minutes' or r.observed_at>stamp+interval '10 seconds' or r.directory is null then raise exception 'Current refund directory unavailable';end if;
 select value into entry from jsonb_array_elements(r.directory) where value->>'id'=p_proposal::text;
 if not hq_owner_finance.valid_refund_packet(p_department,entry,stamp) or entry->>'digest' is distinct from p_digest then raise exception 'Exact current refund submission required';end if;
 source:=entry->'packet';
 select hq_owner_finance.email_digest(u.email) into own_hash from auth.users u where u.id=actor;
 if own_hash is null or own_hash in (source->>'requester',source->>'reviewer') then raise exception 'Owner must be independent';end if;
 if exists(select 1 from hq_owner_finance.refund_command c left join hq_owner_finance.refund_receipt z on z.command_id=c.id
 where c.department=p_department and c.proposal_id=p_proposal and z.result is distinct from 'rejected')
 then raise exception 'Refund decision already recorded';end if;
 until_at:=least(stamp+interval '24 hours',(source->>'expires_at')::timestamptz,(m->>'valid_until')::timestamptz);
 if until_at<=stamp+interval '2 minutes' then raise exception 'Insufficient decision validity';end if;
 body:=jsonb_build_object('version',1,'kind','exceptional_refund','department',p_department,'id',p_id,'proposal_id',p_proposal,
 'submission_digest',p_digest,'source_digest',source->>'source_digest','amount_centavos',source->>'amount_centavos',
 'owner_id',actor,'owner_email_digest',own_hash,'decision_ref',hq_owner_finance.digest(jsonb_build_array(btrim(p_reference))),
 'evidence_review_digest',hq_owner_finance.digest(jsonb_build_array(btrim(p_evidence_review))),'approved',p_approved,
 'apply_by',least(stamp+interval '10 minutes',until_at),'valid_until',until_at);
 insert into hq_owner_finance.refund_command(id,department,proposal_id,owner_id,mandate_digest,packet,digest,source_packet,decision_ref,evidence_review_ref,recorded_at)
 values(p_id,p_department,p_proposal,actor,hq_owner_finance.digest(m),body,hq_owner_finance.digest(body),source,btrim(p_reference),btrim(p_evidence_review),stamp);
 return p_id;
end $$;

create function public.hq_owner_refund_workspace()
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
 'recorded_at',c.recorded_at,'state',coalesce(z.result,'awaiting_department'),'remote_at',z.remote_at) order by c.recorded_at desc,c.id),'[]'::jsonb)
 from (select * from hq_owner_finance.refund_command order by recorded_at desc,id limit 100)c
 left join hq_owner_finance.refund_receipt z on z.command_id=c.id));
end $$;

-- Deliberately separate queue from procurement so rolling upgrade never submits a
-- refund command to the old procurement endpoint. Only trusted scheduler/operator.
create function hq_owner_finance.run_refund_exchange()
returns integer language plpgsql set search_path='' set timezone='UTC' as $$
declare j hq_owner_finance.refund_route;cfg hq_warehouse.transfer_route;reply net._http_response;
 cmd hq_owner_finance.refund_command;packet jsonb;ts timestamptz;expiry bigint;message text;signature text;
 req bigint;pending_id uuid;handled integer:=0;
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
 update hq_owner_finance.refund_route set request_id=null,requested_at=null,pending=null,failures=0,next_attempt=now() where department=j.department;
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
 expiry:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;
 message:=concat_ws('|','loxada-owner-refund-v1',cfg.project_ref,hq_owner_finance.digest(packet),expiry);
 select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=cfg.signing_secret;
 req:=net.http_post(url=>'https://'||cfg.project_ref||'.supabase.co/rest/v1/rpc/department_refund_owner_exchange',
 headers=>jsonb_build_object('Content-Type','application/json','apikey',cfg.public_api_key),
 body=>jsonb_build_object('p_project',cfg.project_ref,'p_payload',packet,'p_expires',expiry,'p_signature',signature),timeout_milliseconds=>15000);
 update hq_owner_finance.refund_route set request_id=req,requested_at=ts,pending=pending_id,next_attempt=now()+interval '30 seconds' where department=j.department;
 handled:=handled+1;
 exception when others then
 if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
 update hq_owner_finance.refund_route set request_id=null,requested_at=null,pending=null,failures=least(failures+1,1000000),
 next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where department=j.department;
 end;end loop;return handled;
end $$;
revoke all on function hq_owner_finance.accept_refund_response(text,text,timestamptz,uuid,jsonb),hq_owner_finance.run_refund_exchange() from public,anon,authenticated,service_role;
revoke all on function public.hq_owner_decide_refund(uuid,text,uuid,text,boolean,text,text),public.hq_owner_refund_workspace() from public,anon,authenticated,service_role;
grant execute on function public.hq_owner_decide_refund(uuid,text,uuid,text,boolean,text,text),public.hq_owner_refund_workspace() to authenticated;
