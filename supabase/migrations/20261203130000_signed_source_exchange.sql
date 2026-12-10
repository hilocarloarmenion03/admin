-- Poll approved cases via existing fixed signed department routes.
create table hq_opportunities.source_observation(
 proposal_id uuid primary key references hq_opportunities.proposals,
 state text not null check(state in ('active','unavailable')),
 observed_at timestamptz not null
);
create table hq_opportunities.source_scan(
 dataset text primary key references hq_warehouse.transfer_route,
 cursor_id uuid,
 feedback jsonb not null default '[]'::jsonb,
 request_id bigint,
 requested_at timestamptz,
 next_attempt timestamptz not null default now(),
 last_success timestamptz,
 last_outcome text not null default 'not_checked',
 failures integer not null default 0,
 last_rows integer not null default 0,
 last_blocked integer not null default 0,
 check(dataset in ('manga_title_engagement_monthly','anime_title_viewing_monthly')),
 check(jsonb_typeof(feedback)='array' and jsonb_array_length(feedback)<=20),
 check((request_id is null)=(requested_at is null))
);
alter table hq_opportunities.source_observation enable row level security;
alter table hq_opportunities.source_scan enable row level security;
revoke all on hq_opportunities.source_observation,hq_opportunities.source_scan from public,anon,authenticated,service_role;
insert into hq_opportunities.source_scan(dataset)
select dataset from hq_warehouse.transfer_route where dataset in ('manga_title_engagement_monthly','anime_title_viewing_monthly');

-- A current HQ warehouse approval alone cannot prove the source case remains approved.
-- With no fresh successful observation, investigation approval/export fails closed.
create or replace function hq_opportunities.case_evidence(p_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$
 select hq_opportunities.bound_evidence(p.path,p.period_start,p.subject_ref,p.evidence_revision,b.evidence_digest)
 from hq_opportunities.proposals p join hq_opportunities.case_binding b on b.proposal_id=p.id
 join hq_opportunities.source_observation o on o.proposal_id=p.id
 where p.id=p_id and b.revoked_at is null and b.approved_until>now()
 and o.state='active' and o.observed_at>now()-interval '10 minutes'
$$;

create function hq_opportunities.accept_source_page(p_dataset text,p_project text,p_after uuid,p_requested timestamptz,p_body jsonb)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare row_value jsonb; packet jsonb; item_id uuid; appr uuid; prev uuid:=p_after; path_name text;
 id uuid; existing_approval uuid; seen_at timestamptz; total int:=0; blocked int:=0; feedback jsonb:='[]'::jsonb; ack jsonb;
begin
 path_name:=case p_dataset when 'manga_title_engagement_monthly' then 'manga_to_anime' when 'anime_title_viewing_monthly' then 'anime_to_merch' end;
 if path_name is null or not exists(select 1 from hq_warehouse.transfer_route r where r.dataset=p_dataset and r.project_ref=p_project)
 or jsonb_typeof(p_body) is distinct from 'object' or not(p_body ?& array['version','project','action','observed_at','rows'])
 or p_body-array['version','project','action','observed_at','rows']<>'{}'::jsonb or p_body->'version' is distinct from '1'::jsonb
 or p_body->>'project' is distinct from p_project or p_body->>'action' is distinct from 'source_scan'
 or jsonb_typeof(p_body->'rows') is distinct from 'array' or jsonb_array_length(p_body->'rows')>20 then raise exception 'Invalid source response'; end if;
 seen_at:=(p_body->>'observed_at')::timestamptz;
 if seen_at is null or seen_at<p_requested-interval '10 seconds' or seen_at>statement_timestamp()+interval '10 seconds' or seen_at<=statement_timestamp()-interval '3 minutes' then raise exception 'Stale source response'; end if;
 for row_value in select value from jsonb_array_elements(p_body->'rows') loop
  if jsonb_typeof(row_value) is distinct from 'object' or not(row_value ?& array['case_id','approval_ref','packet']) or row_value-array['case_id','approval_ref','packet']<>'{}'::jsonb then raise exception 'Invalid source row';end if;
  item_id:=(row_value->>'case_id')::uuid;appr:=(row_value->>'approval_ref')::uuid;
  if item_id is null or appr is null or (prev is not null and item_id<=prev) then raise exception 'Invalid source cursor';end if;
  prev:=item_id;total:=total+1;packet:=row_value->'packet';
  select p.id,p.approval_ref into id,existing_approval from hq_opportunities.proposals p join hq_opportunities.case_binding b on b.proposal_id=p.id
    where p.path=path_name and p.source_case=item_id and p.revision=1;
  if id is not null and existing_approval is distinct from appr then raise exception 'Conflicting approval identity';end if;
  if packet='null'::jsonb then
   if id is not null then insert into hq_opportunities.source_observation values(id,'unavailable',seen_at)
    on conflict(proposal_id) do update set state=excluded.state,observed_at=excluded.observed_at where hq_opportunities.source_observation.observed_at<=excluded.observed_at;end if;
  else
   if jsonb_typeof(packet) is distinct from 'object' or packet->>'path' is distinct from path_name or (packet->>'source_case')::uuid is distinct from item_id or (packet->>'approval_ref')::uuid is distinct from appr then raise exception 'Wrong source scope';end if;
   begin
    id:=hq_opportunities.intake_case(packet);
    insert into hq_opportunities.source_observation values(id,'active',seen_at)
    on conflict(proposal_id) do update set state=excluded.state,observed_at=excluded.observed_at where hq_opportunities.source_observation.observed_at<=excluded.observed_at;
   exception when others then
    -- Hold for recheck when the exact HQ publication is missing or invalid; no payload/errors stored.
    blocked:=blocked+1;
    if id is not null then insert into hq_opportunities.source_observation values(id,'unavailable',seen_at)
     on conflict(proposal_id) do update set state=excluded.state,observed_at=excluded.observed_at where hq_opportunities.source_observation.observed_at<=excluded.observed_at;end if;
   end;
  end if;
  if id is not null then
   select jsonb_build_object('case_id',p.source_case,'approval_ref',p.approval_ref,'hq_case',p.id,'received_at',p.submitted_at,'outcome',d.outcome,'decided_at',d.decided_at)
   into ack from hq_opportunities.proposals p left join hq_opportunities.decisions d on d.proposal_id=p.id where p.id=id and p.approval_ref=appr;
   if ack is not null then feedback:=feedback||jsonb_build_array(ack);end if;
  end if;
 end loop;
 return jsonb_build_object('next_cursor',case when total=20 then prev else null end,'feedback',feedback,'rows',total,'blocked',blocked);
end $$;

create function hq_opportunities.run_source_exchange() returns integer language plpgsql security invoker set search_path='' as $$
declare j hq_opportunities.source_scan; route hq_warehouse.transfer_route; reply net._http_response; result jsonb;
 payload jsonb; expires bigint; message text; signature text; req bigint; handled integer:=0;
begin
 for j in select * from hq_opportunities.source_scan where next_attempt<=now() order by next_attempt for update skip locked loop
  begin
   select * into strict route from hq_warehouse.transfer_route where dataset=j.dataset;
   if j.request_id is not null then
    select * into reply from net._http_response where id=j.request_id;
    if not found and now()<j.requested_at+interval '2 minutes' then continue;end if;
    if reply.status_code is distinct from 200 or reply.content is null or octet_length(reply.content)>200000 then raise exception 'Source unavailable';end if;
    result:=hq_opportunities.accept_source_page(j.dataset,route.project_ref,j.cursor_id,j.requested_at,reply.content::jsonb);
    delete from net._http_response where id=j.request_id;
    update hq_opportunities.source_scan set cursor_id=(result->>'next_cursor')::uuid,feedback=result->'feedback',request_id=null,requested_at=null,
      last_success=now(),last_outcome=case when (result->>'blocked')::int>0 then 'publication_pending' else 'checked' end,failures=0,last_rows=(result->>'rows')::int,last_blocked=(result->>'blocked')::int,next_attempt=now() where dataset=j.dataset;
    -- Queue next page on the next run, using the committed cursor and feedback.
    handled:=handled+1;continue;
   end if;
   payload:=jsonb_build_object('after',j.cursor_id,'feedback',j.feedback);
   expires:=floor(extract(epoch from clock_timestamp()+interval '90 seconds'))::bigint;
   message:=concat_ws('|','loxada-case-exchange-v1',route.project_ref,'source_scan',encode(sha256(convert_to(payload::text,'UTF8')),'hex'),expires);
   select encode(pgsodium.crypto_sign_detached(convert_to(message,'UTF8'),decode(decrypted_secret,'hex')),'hex')
     into strict signature from vault.decrypted_secrets where id=route.signing_secret;
   req:=net.http_post(url=>'https://'||route.project_ref||'.supabase.co/rest/v1/rpc/department_case_exchange',
     headers=>jsonb_build_object('Content-Type','application/json','apikey',route.public_api_key),
     body=>jsonb_build_object('p_project',route.project_ref,'p_action','source_scan','p_payload',payload,'p_expires',expires,'p_signature',signature),timeout_milliseconds=>15000);
   update hq_opportunities.source_scan set request_id=req,requested_at=clock_timestamp(),next_attempt=now()+interval '30 seconds' where dataset=j.dataset;
   handled:=handled+1;
  exception when others then
   if j.request_id is not null then delete from net._http_response where id=j.request_id;end if;
   update hq_opportunities.source_scan set request_id=null,requested_at=null,failures=least(failures+1,1000000),last_outcome='retrying',next_attempt=now()+least(15,1<<least(failures,4))*interval '1 minute' where dataset=j.dataset;
  end;
 end loop;
 return handled;
end $$;

create function public.hq_opportunity_exchange_status() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 perform hq_opportunities.require_executive();
 return (select coalesce(jsonb_agg(jsonb_build_object('dataset',dataset,'last_success',last_success,'status',case when last_success is null or last_success<now()-interval '10 minutes' then 'unavailable' else last_outcome end,'blocked',case when last_success>now()-interval '10 minutes' then last_blocked else null end) order by dataset),'[]'::jsonb)
 from hq_opportunities.source_scan s where hq_opportunities.has_case_audience(case s.dataset when 'manga_title_engagement_monthly' then 'manga_to_anime' else 'anime_to_merch' end));
end $$;
revoke all on function hq_opportunities.accept_source_page(text,text,uuid,timestamptz,jsonb),hq_opportunities.run_source_exchange(),hq_opportunities.case_evidence(uuid) from public,anon,authenticated,service_role;
revoke all on function public.hq_opportunity_exchange_status() from public,anon,authenticated,service_role;
grant execute on function public.hq_opportunity_exchange_status() to authenticated;
select cron.schedule('hq-signed-opportunity-source-exchange','* * * * *','select hq_opportunities.run_source_exchange()');
