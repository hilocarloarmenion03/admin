create table hq_opportunities.outcome_objective(
 proposal_id uuid primary key references hq_opportunities.proposals(id),
 metric text not null check(metric in ('verified_ends','delivered_units')),
 target bigint not null check(target between 1 and 1000000000),
 window_start date not null, window_end date not null,
 rationale text not null check(length(btrim(rationale)) between 1 and 500),
 recorded_by uuid not null references auth.users(id),
 recorded_at timestamptz not null default statement_timestamp(),
 check(window_end=window_start+30)
);
alter table hq_opportunities.outcome_objective enable row level security;
revoke all on hq_opportunities.outcome_objective from public,anon,authenticated,service_role;
create function public.hq_record_outcome_objective(p_case uuid,p_metric text,p_target bigint,p_start date,p_rationale text)
returns void language plpgsql security definer set search_path='' as $$
declare p hq_opportunities.proposals; today date:=(statement_timestamp() at time zone 'Asia/Manila')::date; expected_metric text;
begin
perform hq_opportunities.require_executive();
select * into p from hq_opportunities.proposals where id=p_case for share;
if not found or not hq_opportunities.has_case_audience(p.path) then raise insufficient_privilege;end if;
expected_metric:=case p.path when 'manga_to_anime' then 'verified_ends' when 'anime_to_merch' then 'delivered_units' else null end;
if not exists(select 1 from hq_opportunities.decisions d where d.proposal_id=p.id and d.outcome='investigate')
or exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision)
or expected_metric is null or p_metric is distinct from expected_metric
or p_target is null or p_target not between 1 and 1000000000 or p_start is null or p_start<=today or p_start>today+365
or length(btrim(coalesce(p_rationale,''))) not between 1 and 500 then raise exception 'Current investigation, valid prospective target and rationale required';end if;
insert into hq_opportunities.outcome_objective(proposal_id,metric,target,window_start,window_end,rationale,recorded_by) values(p.id,p_metric,p_target,p_start,p_start+30,btrim(p_rationale),auth.uid());
end $$;
create function public.hq_outcome_objective(p_case uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare p hq_opportunities.proposals;
begin
perform hq_opportunities.require_executive();
select * into p from hq_opportunities.proposals where id=p_case;
if not found or not hq_opportunities.has_case_audience(p.path) then raise insufficient_privilege;end if;
return jsonb_build_object('metric',case p.path when 'manga_to_anime' then 'verified_ends' when 'anime_to_merch' then 'delivered_units' end,
'can_plan',exists(select 1 from hq_opportunities.decisions d where d.proposal_id=p.id and d.outcome='investigate') and not exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision) and not exists(select 1 from hq_opportunities.outcome_objective o where o.proposal_id=p.id),
'objective',(select jsonb_build_object('metric',o.metric,'target',o.target::text,'window_start',o.window_start,'window_end',o.window_end,'rationale',o.rationale,'recorded_at',o.recorded_at) from hq_opportunities.outcome_objective o where o.proposal_id=p.id));
end $$;
revoke all on function public.hq_record_outcome_objective(uuid,text,bigint,date,text),public.hq_outcome_objective(uuid) from public,anon,authenticated,service_role;
grant execute on function public.hq_record_outcome_objective(uuid,text,bigint,date,text),public.hq_outcome_objective(uuid) to authenticated;