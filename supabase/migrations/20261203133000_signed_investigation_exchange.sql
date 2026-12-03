-- Downstream signed delivery, expiring authorization, reviewed result return.
create table hq_opportunities.decision_release(
 proposal_id uuid primary key references hq_opportunities.decisions(proposal_id),
 digest text not null check(digest ~ '^[0-9a-f]{64}$'),
 reviewer_ref text not null check(length(btrim(reviewer_ref)) between 1 and 160),
 review_ref text not null check(length(btrim(review_ref)) between 1 and 200),
 approved_at timestamptz not null default statement_timestamp(),
 valid_until timestamptz not null, revoked_at timestamptz,
 check(valid_until>approved_at)
);
create table hq_opportunities.delivery_observation(
 proposal_id uuid primary key references hq_opportunities.decision_release,
 received_at timestamptz, active boolean not null,
 observed_at timestamptz not null, result_current boolean not null default false,
 result_digest text check(result_digest ~ '^[0-9a-f]{64}$')
);
create table hq_opportunities.investigation_scan(
 dataset text primary key references hq_warehouse.transfer_route,
 cursor_id uuid, request_id bigint, requested_at timestamptz, pending jsonb,
 next_attempt timestamptz not null default now(), last_success timestamptz,
 last_outcome text not null default 'not_checked', failures int not null default 0,
 last_rows int not null default 0,
 check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily')),
 check((request_id is null)=(requested_at is null)),check((request_id is null)=(pending is null))
);
alter table hq_opportunities.decision_release enable row level security;
alter table hq_opportunities.delivery_observation enable row level security;
alter table hq_opportunities.investigation_scan enable row level security;
revoke all on hq_opportunities.decision_release,hq_opportunities.delivery_observation,hq_opportunities.investigation_scan from public,anon,authenticated,service_role;
insert into hq_opportunities.investigation_scan(dataset)
select dataset from hq_warehouse.transfer_route where dataset in ('anime_title_viewing_monthly','merch_inventory_daily');
-- Canonical timestamps used in the original decision digest across databases.
alter function hq_opportunities.export_investigation(uuid) set timezone='UTC';
alter function hq_opportunities.import_receipt(jsonb) set timezone='UTC';

create function hq_opportunities.approve_decision_release(p_id uuid,p_reviewer text,p_review text,p_until timestamptz) returns void
language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare packet jsonb;
begin
 packet:=hq_opportunities.export_investigation(p_id);
 if packet is null or p_until is null or p_until<=now() or p_until>now()+interval '7 days' then raise exception 'Invalid decision release';end if;
 insert into hq_opportunities.decision_release(proposal_id,digest,reviewer_ref,review_ref,valid_until)
 values(p_id,encode(sha256(convert_to(packet::text,'UTF8')),'hex'),p_reviewer,p_review,p_until);
end $$;

create function hq_opportunities.prepare_investigation_page(p_dataset text,p_after uuid,p_checked timestamptz) returns jsonb
language plpgsql stable security invoker set search_path='' set timezone='UTC' as $$
declare x record; packet jsonb; lease_until timestamptz; items jsonb:='[]'::jsonb; refs jsonb:='[]'::jsonb; path_name text;
begin
 path_name:=case p_dataset when 'anime_title_viewing_monthly' then 'manga_to_anime' when 'merch_inventory_daily' then 'anime_to_merch' end;
 if path_name is null then raise exception 'Invalid route';end if;
 for x in select p.id,d.digest,d.valid_until,d.revoked_at,b.approved_until,o.observed_at as source_seen,v.result_digest
 from hq_opportunities.decision_release d join hq_opportunities.proposals p on p.id=d.proposal_id
 join hq_opportunities.case_binding b on b.proposal_id=p.id
 left join hq_opportunities.source_observation o on o.proposal_id=p.id
 left join hq_opportunities.delivery_observation v on v.proposal_id=p.id
 where p.path=path_name and (p_after is null or p.id>p_after) order by p.id limit 20
 loop
  packet:=null;lease_until:=null;
  if x.revoked_at is null and x.valid_until>p_checked and x.source_seen is not null then
   packet:=hq_opportunities.export_investigation(x.id);
   if packet is not null and encode(sha256(convert_to(packet::text,'UTF8')),'hex')=x.digest then
    lease_until:=least(p_checked+interval '5 minutes',x.valid_until,x.approved_until,x.source_seen+interval '10 minutes');
    if lease_until<=p_checked+interval '30 seconds' then packet:=null;lease_until:=null;end if;
   else packet:=null;end if;
  end if;
  items:=items||jsonb_build_array(jsonb_build_object('id',x.id,'packet',packet,'active_until',lease_until,'confirmed_result',x.result_digest));
  refs:=refs||jsonb_build_array(jsonb_build_object('id',x.id,'digest',x.digest,'active',packet is not null));
 end loop;
 return jsonb_build_object('payload',jsonb_build_object('checked_at',p_checked,'items',items),'refs',refs);
end $$;

create function hq_opportunities.accept_investigation_page(p_dataset text,p_project text,p_checked timestamptz,p_refs jsonb,p_body jsonb) returns integer
language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare x jsonb; ref jsonb; receipt jsonb; key_id uuid; received timestamptz; digest text; active_state boolean; result_current boolean; result_fp text; seen uuid[]:='{}'; path_name text;
begin
 path_name:=case p_dataset when 'anime_title_viewing_monthly' then 'manga_to_anime' when 'merch_inventory_daily' then 'anime_to_merch' end;
 if path_name is null or not exists(select 1 from hq_warehouse.transfer_route r where r.dataset=p_dataset and r.project_ref=p_project)
 or jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','rows']) or p_body-array['version','project','checked_at','rows']<>'{}'::jsonb
 or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project
 or (p_body->>'checked_at')::timestamptz is distinct from p_checked
 or p_checked<statement_timestamp()-interval '3 minutes'
 or jsonb_typeof(p_body->'rows') is distinct from 'array' or jsonb_array_length(p_body->'rows')<>jsonb_array_length(p_refs) then raise exception 'Invalid response';end if;
 for x in select value from jsonb_array_elements(p_body->'rows') loop
  if jsonb_typeof(x) is distinct from 'object' or not(x ?& array['id','received_at','decision_digest','active','receipt']) or x-array['id','received_at','decision_digest','active','receipt']<>'{}'::jsonb or jsonb_typeof(x->'active') is distinct from 'boolean' then raise exception 'Invalid row';end if;
  key_id:=(x->>'id')::uuid;received:=(x->>'received_at')::timestamptz;digest:=x->>'decision_digest';active_state:=(x->>'active')::boolean;receipt:=x->'receipt';
  if key_id is null or key_id=any(seen) then raise exception 'Duplicate response';end if;seen:=array_append(seen,key_id);
  select value into ref from jsonb_array_elements(p_refs) where value->>'id'=key_id::text;
  if ref is null or not exists(select 1 from hq_opportunities.proposals p join hq_opportunities.decision_release d on d.proposal_id=p.id where p.id=key_id and p.path=path_name and d.digest=ref->>'digest') then raise exception 'Unexpected case';end if;
  if received is null then
   if digest is not null or active_state or receipt<>'null'::jsonb or (ref->>'active')::boolean then raise exception 'Invalid receipt';end if;
  else
   if digest is distinct from ref->>'digest' or received>statement_timestamp()+interval '10 seconds' or received<(select decided_at from hq_opportunities.decisions where proposal_id=key_id) then raise exception 'Wrong decision receipt';end if;
   if active_state and not (ref->>'active')::boolean then raise exception 'Pause not confirmed';end if;
  end if;
  result_current:=false;result_fp:=null;
  if receipt<>'null'::jsonb then
   if received is null or receipt->>'hq_case' is distinct from key_id::text or receipt->>'decision_digest' is distinct from digest then raise exception 'Receipt mismatch';end if;
   perform hq_opportunities.import_receipt(receipt);
   if receipt->>'conclusion' is not null then result_current:=true;result_fp:=encode(sha256(convert_to(receipt::text,'UTF8')),'hex');end if;
  end if;
  insert into hq_opportunities.delivery_observation(proposal_id,received_at,active,observed_at,result_current,result_digest)
   values(key_id,received,active_state,p_checked,result_current,result_fp)
   on conflict(proposal_id) do update set received_at=coalesce(hq_opportunities.delivery_observation.received_at,excluded.received_at),active=excluded.active,observed_at=excluded.observed_at,result_current=excluded.result_current,result_digest=coalesce(excluded.result_digest,hq_opportunities.delivery_observation.result_digest)
   where hq_opportunities.delivery_observation.observed_at<=excluded.observed_at and (hq_opportunities.delivery_observation.received_at is null or hq_opportunities.delivery_observation.received_at=excluded.received_at);
  if not found then raise exception 'Conflicting delivery observation';end if;
 end loop;
 return cardinality(seen);
end $$;

create function hq_opportunities.run_investigation_exchange() returns integer language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare j hq_opportunities.investigation_scan; route hq_warehouse.transfer_route; reply net._http_response; prepared jsonb; payload jsonb; refs jsonb; ts timestamptz; expires bigint; message text; signature text; req bigint; handled int:=0; total int;
begin
 for j in select * from hq_opportunities.investigation_scan where next_attempt<=now() order by next_attempt for update skip locked loop
 begin
  select * into strict route from hq_warehouse.transfer_route where dataset=j.dataset;
  if j.request_id is not null then
   select * into reply from net._http_response where id=j.request_id;
   if not found and now()<j.requested_at+interval '2 minutes' then continue;end if;
   if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>200000 then raise exception 'Receiver unavailable';end if;
   total:=hq_opportunities.accept_investigation_page(j.dataset,route.project_ref,j.requested_at,j.pending,reply.content::jsonb);
   delete from net._http_response where id=j.request_id;
   update hq_opportunities.investigation_scan set cursor_id=case when total=20 then (j.pending->19->>'id')::uuid else null end,request_id=null,requested_at=null,pending=null,last_success=now(),last_outcome='checked',last_rows=total,failures=0,next_attempt=now() where dataset=j.dataset;
   handled:=handled+1;continue;
  end if;
  ts:=clock_timestamp();
  prepared:=hq_opportunities.prepare_investigation_page(j.dataset,j.cursor_id,ts);payload:=prepared->'payload';refs:=prepared->'refs';
  expires:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;
  message:=concat_ws('|','loxada-investigation-exchange-v1',route.project_ref,encode(sha256(convert_to(payload::text,'UTF8')),'hex'),expires);
  select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=route.signing_secret;
  req:=net.http_post(url=>'https://'||route.project_ref||'.supabase.co/rest/v1/rpc/department_investigation_exchange',headers=>jsonb_build_object('Content-Type','application/json','apikey',route.public_api_key),
   body=>jsonb_build_object('p_project',route.project_ref,'p_payload',payload,'p_expires',expires,'p_signature',signature),timeout_milliseconds=>15000);
  update hq_opportunities.investigation_scan set request_id=req,requested_at=ts,pending=refs,next_attempt=now()+interval '30 seconds' where dataset=j.dataset;
  handled:=handled+1;
 exception when others then
  if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
  update hq_opportunities.investigation_scan set request_id=null,requested_at=null,pending=null,failures=least(failures+1,1000000),last_outcome='retrying',next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where dataset=j.dataset;
 end;
 end loop;
 return handled;
end $$;

create or replace function public.hq_case_detail(p_id uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare p hq_opportunities.proposals; ev jsonb;
begin
 perform hq_opportunities.require_executive();
 select * into p from hq_opportunities.proposals x where x.id=p_id;
 if not found or not hq_opportunities.has_case_audience(p.path) then raise insufficient_privilege; end if;
 ev:=hq_opportunities.case_evidence(p_id);
 return (select jsonb_build_object('evidence',ev-'permission_id','decided_at',d.decided_at,'acknowledged_at',a.acknowledged_at,'receipt_recorded_at',a.received_at,
 'delivered_at',v.received_at,'delivery_status',case when d.outcome is distinct from 'investigate' then null when q.proposal_id is null then 'awaiting_review' when q.revoked_at is not null or q.valid_until<=now() or ev is null then 'on_hold' when v.received_at is null then 'awaiting_receipt' when v.observed_at<=now()-interval '5 minutes' then 'unconfirmed' when not v.active then 'on_hold' else 'active' end,
 'conclusion',case when v.result_current and v.observed_at>now()-interval '10 minutes' then r.conclusion end,
 'findings',case when v.result_current and v.observed_at>now()-interval '10 minutes' then r.findings end,
 'findings_at',r.recorded_at,'findings_received_at',r.received_at)
 from hq_opportunities.proposals x left join hq_opportunities.decisions d on d.proposal_id=x.id
 left join hq_opportunities.decision_release q on q.proposal_id=x.id left join hq_opportunities.delivery_observation v on v.proposal_id=x.id
 left join hq_opportunities.receipts a on a.proposal_id=x.id left join hq_opportunities.results r on r.proposal_id=x.id where x.id=p_id);
end $$;
revoke all on function hq_opportunities.approve_decision_release(uuid,text,text,timestamptz),hq_opportunities.prepare_investigation_page(text,uuid,timestamptz),hq_opportunities.accept_investigation_page(text,text,timestamptz,jsonb,jsonb),hq_opportunities.run_investigation_exchange() from public,anon,authenticated,service_role;
revoke all on function public.hq_case_detail(uuid) from public,anon,authenticated,service_role;
grant execute on function public.hq_case_detail(uuid) to authenticated;
select cron.schedule('hq-signed-investigation-exchange','* * * * *','select hq_opportunities.run_investigation_exchange()');
