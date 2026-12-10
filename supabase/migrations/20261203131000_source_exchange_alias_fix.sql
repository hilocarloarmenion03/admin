create or replace function hq_opportunities.accept_source_page(p_dataset text,p_project text,p_after uuid,p_requested timestamptz,p_body jsonb)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare row_value jsonb; packet jsonb; item_id uuid; appr uuid; prev uuid:=p_after; path_name text;
 case_key uuid; existing_approval uuid; seen_at timestamptz; total int:=0; blocked int:=0; feedback jsonb:='[]'::jsonb; ack jsonb;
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
  select p.id,p.approval_ref into case_key,existing_approval from hq_opportunities.proposals p join hq_opportunities.case_binding b on b.proposal_id=p.id
    where p.path=path_name and p.source_case=item_id and p.revision=1;
  if case_key is not null and existing_approval is distinct from appr then raise exception 'Conflicting approval identity';end if;
  if packet='null'::jsonb then
   if case_key is not null then insert into hq_opportunities.source_observation values(case_key,'unavailable',seen_at)
    on conflict(proposal_id) do update set state=excluded.state,observed_at=excluded.observed_at where hq_opportunities.source_observation.observed_at<=excluded.observed_at;end if;
  else
   if jsonb_typeof(packet) is distinct from 'object' or packet->>'path' is distinct from path_name or (packet->>'source_case')::uuid is distinct from item_id or (packet->>'approval_ref')::uuid is distinct from appr then raise exception 'Wrong source scope';end if;
   begin
    case_key:=hq_opportunities.intake_case(packet);
    insert into hq_opportunities.source_observation values(case_key,'active',seen_at)
    on conflict(proposal_id) do update set state=excluded.state,observed_at=excluded.observed_at where hq_opportunities.source_observation.observed_at<=excluded.observed_at;
   exception when others then
    -- Hold for recheck when the exact HQ publication is missing or invalid; no payload/errors stored.
    blocked:=blocked+1;
    if case_key is not null then insert into hq_opportunities.source_observation values(case_key,'unavailable',seen_at)
     on conflict(proposal_id) do update set state=excluded.state,observed_at=excluded.observed_at where hq_opportunities.source_observation.observed_at<=excluded.observed_at;end if;
   end;
  end if;
  if case_key is not null then
   select jsonb_build_object('case_id',p.source_case,'approval_ref',p.approval_ref,'hq_case',p.id,'received_at',p.submitted_at,'outcome',d.outcome,'decided_at',d.decided_at)
   into ack from hq_opportunities.proposals p left join hq_opportunities.decisions d on d.proposal_id=p.id where p.id=case_key and p.approval_ref=appr;
   if ack is not null then feedback:=feedback||jsonb_build_array(ack);end if;
  end if;
 end loop;
 return jsonb_build_object('next_cursor',case when total=20 then prev else null end,'feedback',feedback,'rows',total,'blocked',blocked);
end $$;

revoke all on function hq_opportunities.accept_source_page(text,text,uuid,timestamptz,jsonb) from public,anon,authenticated,service_role;
