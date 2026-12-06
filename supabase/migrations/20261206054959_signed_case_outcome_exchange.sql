-- Read-only outcome exchange. Same configured HTTPS routes and signing keys, separate signature domain.
create table hq_opportunities.outcome_scan(
 dataset text primary key references hq_warehouse.transfer_route(dataset),
 cursor_id uuid, request_id bigint, requested_at timestamptz,pending jsonb,
 next_attempt timestamptz not null default now(),last_success timestamptz,
 failures integer not null default 0,
 check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily')),
 check((request_id is null)=(requested_at is null)),check((request_id is null)=(pending is null))
);
create table hq_opportunities.outcome_report(
 proposal_id uuid not null references hq_opportunities.outcome_objective(proposal_id),
 snapshot_id uuid not null,digest text not null check(digest ~ '^[0-9a-f]{64}$'),
 metric text not null check(metric in ('verified_ends','delivered_units')),
 actual numeric(20,0) not null check(actual>=0),
 window_end date not null,approved_at timestamptz not null,valid_until timestamptz not null,
 received_at timestamptz not null default statement_timestamp(),
 primary key(proposal_id,snapshot_id),check(valid_until>approved_at)
);
create table hq_opportunities.outcome_check(
 proposal_id uuid primary key references hq_opportunities.outcome_objective(proposal_id),
 snapshot_id uuid,checked_at timestamptz not null,
 foreign key(proposal_id,snapshot_id) references hq_opportunities.outcome_report(proposal_id,snapshot_id)
);
alter table hq_opportunities.outcome_scan enable row level security;
alter table hq_opportunities.outcome_report enable row level security;
alter table hq_opportunities.outcome_check enable row level security;
revoke all on hq_opportunities.outcome_scan,hq_opportunities.outcome_report,hq_opportunities.outcome_check from public,anon,authenticated,service_role;
insert into hq_opportunities.outcome_scan(dataset) select dataset from hq_warehouse.transfer_route where dataset in ('anime_title_viewing_monthly','merch_inventory_daily');
create function hq_opportunities.prepare_outcome_page(p_dataset text,p_after uuid,p_checked timestamptz) returns jsonb
language sql stable security invoker set search_path='' set timezone='UTC' as $$
select jsonb_build_object('checked_at',p_checked,'items',coalesce(jsonb_agg(to_jsonb(x) order by x.id),'[]'::jsonb))
from (select p.id,d.digest decision_digest,o.window_end,o.metric from hq_opportunities.outcome_objective o
join hq_opportunities.proposals p on p.id=o.proposal_id join hq_opportunities.decision_release d on d.proposal_id=p.id
where p.path=case p_dataset when 'anime_title_viewing_monthly' then 'manga_to_anime' when 'merch_inventory_daily' then 'anime_to_merch' end
and d.revoked_at is null and o.window_end between (p_checked at time zone 'Asia/Manila')::date-7 and (p_checked at time zone 'Asia/Manila')::date
and (p_after is null or p.id>p_after)
and not exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision)
order by p.id limit 20) x
$$;
create function hq_opportunities.accept_outcome_page(p_dataset text,p_project text,p_checked timestamptz,p_items jsonb,p_body jsonb) returns integer
language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare x jsonb; ref jsonb; report jsonb; case_key uuid; snap uuid; seen uuid[]:='{}'; reviewed timestamptz; expiry timestamptz; path_name text;
begin
path_name:=case p_dataset when 'anime_title_viewing_monthly' then 'manga_to_anime' when 'merch_inventory_daily' then 'anime_to_merch' end;
if path_name is null or not exists(select 1 from hq_warehouse.transfer_route where dataset=p_dataset and project_ref=p_project)
or p_checked<statement_timestamp()-interval '3 minutes' or p_checked>statement_timestamp()+interval '10 seconds'
or jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','checked_at','rows']) or p_body-array['version','project','checked_at','rows']<>'{}'::jsonb
or p_body->'version' is distinct from '1'::jsonb or p_body->>'project' is distinct from p_project or (p_body->>'checked_at')::timestamptz is distinct from p_checked
or jsonb_typeof(p_items) is distinct from 'array' or jsonb_array_length(p_items)>20
or jsonb_typeof(p_body->'rows') is distinct from 'array' or jsonb_array_length(p_body->'rows')<>jsonb_array_length(p_items) then raise exception 'Invalid outcome response';end if;
for x in select value from jsonb_array_elements(p_body->'rows') loop
 if jsonb_typeof(x) is distinct from 'object' or not(x ?& array['id','report']) or x-array['id','report']<>'{}'::jsonb then raise exception 'Invalid outcome row';end if;
 case_key:=(x->>'id')::uuid; report:=x->'report'; snap:=null;
 if case_key is null or case_key=any(seen) then raise exception 'Duplicate case';end if;
 seen:=array_append(seen,case_key);
 select value into ref from jsonb_array_elements(p_items) where value->>'id'=case_key::text;
 if ref is null or not exists(select 1 from hq_opportunities.outcome_objective o join hq_opportunities.proposals p on p.id=o.proposal_id join hq_opportunities.decision_release d on d.proposal_id=p.id
 where o.proposal_id=case_key and p.path=path_name and o.metric=ref->>'metric' and o.window_end=(ref->>'window_end')::date and d.digest=ref->>'decision_digest' and d.revoked_at is null
 and not exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision)) then raise exception 'Unexpected case scope';end if;
 if report<>'null'::jsonb then
  if jsonb_typeof(report) is distinct from 'object' or not(report ?& array['snapshot_id','digest','metric','actual','window_end','approved_at','valid_until']) or report-array['snapshot_id','digest','metric','actual','window_end','approved_at','valid_until']<>'{}'::jsonb
  or report->>'metric' is distinct from ref->>'metric' or report->>'window_end' is distinct from ref->>'window_end'
  or coalesce(report->>'digest','') !~ '^[0-9a-f]{64}$' or coalesce(report->>'actual','') !~ '^[0-9]{1,20}$' then raise exception 'Invalid reviewed report';end if;
  snap:=(report->>'snapshot_id')::uuid;reviewed:=(report->>'approved_at')::timestamptz;expiry:=(report->>'valid_until')::timestamptz;
  if snap is null or reviewed is null or expiry is null or reviewed<((ref->>'window_end')::date::timestamp at time zone 'Asia/Manila') or reviewed>p_checked or expiry<=statement_timestamp() or expiry>reviewed+interval '7 days' then raise exception 'Invalid report validity';end if;
  insert into hq_opportunities.outcome_report(proposal_id,snapshot_id,digest,metric,actual,window_end,approved_at,valid_until)
  values(case_key,snap,report->>'digest',report->>'metric',(report->>'actual')::numeric,(report->>'window_end')::date,reviewed,expiry) on conflict do nothing;
  if not exists(select 1 from hq_opportunities.outcome_report r where r.proposal_id=case_key and r.snapshot_id=snap and r.digest=report->>'digest' and r.metric=report->>'metric' and r.actual=(report->>'actual')::numeric and r.window_end=(report->>'window_end')::date and r.approved_at=reviewed and r.valid_until=expiry) then raise exception 'Conflicting report revision';end if;
 end if;
 insert into hq_opportunities.outcome_check(proposal_id,snapshot_id,checked_at) values(case_key,snap,p_checked) on conflict(proposal_id) do update set snapshot_id=excluded.snapshot_id,checked_at=excluded.checked_at where hq_opportunities.outcome_check.checked_at<excluded.checked_at;
end loop;
return cardinality(seen);
end $$;
create function hq_opportunities.run_outcome_exchange() returns integer
language plpgsql security invoker set search_path='' set timezone='UTC' as $$
declare j hq_opportunities.outcome_scan; route hq_warehouse.transfer_route; reply net._http_response; payload jsonb; ts timestamptz; expires bigint; msg text; signature text; req bigint; handled int:=0; total int;
begin
for j in select * from hq_opportunities.outcome_scan where next_attempt<=now() order by next_attempt for update skip locked loop
 begin
  select * into strict route from hq_warehouse.transfer_route where dataset=j.dataset;
  if j.request_id is not null then
   select * into reply from net._http_response where id=j.request_id;
   if not found and now()<j.requested_at+interval '2 minutes' then continue;end if;
   if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>60000 then raise exception 'Outcome endpoint unavailable';end if;
   total:=hq_opportunities.accept_outcome_page(j.dataset,route.project_ref,j.requested_at,j.pending,reply.content::jsonb);
   delete from net._http_response where id=j.request_id;
   update hq_opportunities.outcome_scan set cursor_id=case when total=20 then (j.pending->19->>'id')::uuid else null end,request_id=null,requested_at=null,pending=null,last_success=now(),failures=0,next_attempt=now()+interval '30 seconds' where dataset=j.dataset;
   handled:=handled+1;continue;
  end if;
  ts:=clock_timestamp();payload:=hq_opportunities.prepare_outcome_page(j.dataset,j.cursor_id,ts);
  expires:=floor(extract(epoch from ts+interval '90 seconds'))::bigint;
  msg:=concat_ws('|','loxada-outcome-exchange-v1',route.project_ref,encode(sha256(convert_to(payload::text,'UTF8')),'hex'),expires);
  select encode(pgsodium.crypto_sign_detached(convert_to(msg,'UTF8'),decode(decrypted_secret,'hex')),'hex') into strict signature from vault.decrypted_secrets where id=route.signing_secret;
  req:=net.http_post(url=>'https://'||route.project_ref||'.supabase.co/rest/v1/rpc/department_outcome_exchange',headers=>jsonb_build_object('Content-Type','application/json','apikey',route.public_api_key),body=>jsonb_build_object('p_project',route.project_ref,'p_payload',payload,'p_expires',expires,'p_signature',signature),timeout_milliseconds=>15000);
  update hq_opportunities.outcome_scan set request_id=req,requested_at=ts,pending=payload->'items',next_attempt=now()+interval '30 seconds' where dataset=j.dataset;
  handled:=handled+1;
 exception when others then
  if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
  update hq_opportunities.outcome_scan set request_id=null,requested_at=null,pending=null,failures=least(failures+1,1000000),next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where dataset=j.dataset;
 end;
end loop;return handled;
end $$;
revoke all on function hq_opportunities.prepare_outcome_page(text,uuid,timestamptz),hq_opportunities.accept_outcome_page(text,text,timestamptz,jsonb,jsonb),hq_opportunities.run_outcome_exchange() from public,anon,authenticated,service_role;
create function public.hq_outcome_result(p_case uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare p hq_opportunities.proposals; o hq_opportunities.outcome_objective;
begin
perform hq_opportunities.require_executive();
select * into p from hq_opportunities.proposals where id=p_case;
if not found or not hq_opportunities.has_case_audience(p.path) then raise insufficient_privilege;end if;
select * into o from hq_opportunities.outcome_objective where proposal_id=p_case;
if not found then return null;end if;
return (select jsonb_build_object('state',case when o.window_end>(now() at time zone 'Asia/Manila')::date then 'not_closed' when d.revoked_at is not null or d.proposal_id is null or exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision) then 'held' when c.checked_at is null or c.checked_at<=now()-interval '10 minutes' then 'unconfirmed' when r.snapshot_id is null or r.valid_until<=now() then 'unavailable' else 'released' end,
'actual',case when d.revoked_at is null and d.proposal_id is not null and not exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision) and c.checked_at>now()-interval '10 minutes' and r.valid_until>now() and r.metric=o.metric and r.window_end=o.window_end then r.actual::text end,
'digest',case when d.revoked_at is null and c.checked_at>now()-interval '10 minutes' and r.valid_until>now() then r.digest end,
'checked_at',c.checked_at,'reviewed_at',case when d.revoked_at is null and c.checked_at>now()-interval '10 minutes' and r.valid_until>now() then r.approved_at end)
from hq_opportunities.outcome_objective x left join hq_opportunities.decision_release d on d.proposal_id=x.proposal_id left join hq_opportunities.outcome_check c on c.proposal_id=x.proposal_id left join hq_opportunities.outcome_report r on r.proposal_id=c.proposal_id and r.snapshot_id=c.snapshot_id where x.proposal_id=p_case);
end $$;
revoke all on function public.hq_outcome_result(uuid) from public,anon,authenticated,service_role;
grant execute on function public.hq_outcome_result(uuid) to authenticated;
select cron.schedule('hq-signed-outcome-exchange','* * * * *','select hq_opportunities.run_outcome_exchange()');
