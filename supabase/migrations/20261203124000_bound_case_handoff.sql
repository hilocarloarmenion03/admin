-- Exact approved engagement evidence and trusted feasibility relay.
create table hq_opportunities.case_binding(
 proposal_id uuid primary key references hq_opportunities.proposals,
 evidence_digest text not null check(evidence_digest ~ '^[a-f0-9]{64}$'),
 approved_until timestamptz not null,
 intake_digest text not null check(intake_digest ~ '^[a-f0-9]{64}$'),
 revoked_at timestamptz
);
create table hq_opportunities.receipts(
 proposal_id uuid primary key references hq_opportunities.decisions(proposal_id),
 decision_digest text not null check(decision_digest ~ '^[a-f0-9]{64}$'),
 acknowledged_at timestamptz not null,
 received_at timestamptz not null default statement_timestamp()
);
create table hq_opportunities.results(
 proposal_id uuid primary key references hq_opportunities.receipts,
 conclusion text not null check(conclusion in ('feasible','not_feasible','needs_information')),
 findings text not null check(length(btrim(findings)) between 1 and 1000),
 recorded_at timestamptz not null,
 received_at timestamptz not null default statement_timestamp()
);
alter table hq_opportunities.case_binding enable row level security;
alter table hq_opportunities.receipts enable row level security;
alter table hq_opportunities.results enable row level security;
revoke all on all tables in schema hq_opportunities from public,anon,authenticated,service_role;

-- No user-facing access; select only the exact current valid published batch, never a different revision.
create function hq_opportunities.bound_evidence(p_path text,p_month date,p_subject text,p_rev integer,p_digest text) returns jsonb
language plpgsql stable security invoker set search_path='' as $$
declare result jsonb;
begin
 if p_path='manga_to_anime' then
 select jsonb_build_object('permission_id',b.permission_id,'dataset','manga_title_engagement_monthly','period',b.month,'revision',b.revision,'through_time',b.through_time,'starts',f.read_starts,'completions',f.read_completions,'distinct_accounts',f.title_distinct_readers)
 into result from hq_warehouse.reading_batch b join hq_warehouse.export_permission p using(permission_id) join hq_warehouse.reading_fact f on f.month=b.month and f.revision=b.revision
 where b.month=p_month and b.revision=p_rev and b.content_digest=p_digest and p.content_digest=b.content_digest and f.work_id=p_subject and b.published_at is not null and b.coverage='released'
 and p.revoked_at is null and now()>=p.valid_from and now()<p.valid_until
 and ((b.month+interval '25 months') at time zone 'Asia/Manila')>now()
 and not exists(select 1 from hq_warehouse.reading_batch n where n.month=b.month and n.revision>b.revision and n.published_at is not null)
 and not exists(select 1 from hq_warehouse.reading_hold k where k.month=b.month and (k.revision is null or k.revision=b.revision) and k.released_at is null);
 elsif p_path='anime_to_merch' then
 select jsonb_build_object('permission_id',b.permission_id,'dataset',b.dataset,'period',b.period,'revision',b.revision,'through_time',b.through_time,'starts',f.watch_starts,'completions',f.watch_completions,'distinct_accounts',f.title_distinct_viewers,'watch_seconds',f.watch_seconds)
 into result from hq_warehouse.department_batch b join hq_warehouse.export_permission p using(permission_id) join hq_warehouse.viewing_fact f using(dataset,period,revision)
 where b.dataset='anime_title_viewing_monthly' and b.period=p_month and b.revision=p_rev and b.content_digest=p_digest and p.content_digest=b.content_digest and f.title_id=p_subject and b.published_at is not null and b.coverage='released'
 and p.revoked_at is null and now()>=p.valid_from and now()<p.valid_until
 and ((b.period+interval '25 months') at time zone 'Asia/Manila')>now()
 and not exists(select 1 from hq_warehouse.department_batch n where n.dataset=b.dataset and n.period=b.period and n.revision>b.revision and n.published_at is not null)
 and not exists(select 1 from hq_warehouse.department_hold k where k.dataset=b.dataset and k.period=b.period and (k.revision is null or k.revision=b.revision) and k.released_at is null);
 end if;
 return result;
end $$;

create function hq_opportunities.case_evidence(p_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$
 select hq_opportunities.bound_evidence(p.path,p.period_start,p.subject_ref,p.evidence_revision,b.evidence_digest)
 from hq_opportunities.proposals p join hq_opportunities.case_binding b on b.proposal_id=p.id
 where p.id=p_id and b.revoked_at is null and b.approved_until>now()
$$;
-- Only a trusted intake operator may relay a source-exported exact approved case after checking source and purpose independently.
create function hq_opportunities.intake_case(packet jsonb) returns uuid language plpgsql security invoker set search_path='' as $$
declare p_month date; ev jsonb; id uuid; fp text:=encode(sha256(convert_to(packet::text,'UTF8')),'hex'); valid_until timestamptz; existing text;
begin
 if jsonb_typeof(packet) is distinct from 'object' or not(packet ?& array['source_case','revision','path','subject_ref','period','evidence_revision','evidence_digest','rationale','rights_inquiry','product_category','approval_ref','approved_until']) or packet-array['source_case','revision','path','subject_ref','period','evidence_revision','evidence_digest','rationale','rights_inquiry','product_category','approval_ref','approved_until']<>'{}'::jsonb then raise exception 'Invalid case package'; end if;
 p_month:=(packet->>'period')::date; valid_until:=(packet->>'approved_until')::timestamptz;
 if extract(day from p_month)<>1 or valid_until<=now() or valid_until>now()+interval '7 days' or (packet->>'revision')::integer is distinct from 1 then raise exception 'Invalid case period or approval'; end if;
 ev:=hq_opportunities.bound_evidence(packet->>'path',p_month,packet->>'subject_ref',(packet->>'evidence_revision')::integer,packet->>'evidence_digest');
 if ev is null then raise exception 'Exact approved published evidence required'; end if;
 insert into hq_opportunities.proposals(path,source_case,revision,subject_ref,period_start,period_end,evidence_ref,evidence_revision,approval_ref,rights_inquiry,rationale,product_category)
 values(packet->>'path',(packet->>'source_case')::uuid,1,packet->>'subject_ref',p_month,(p_month+interval '1 month')::date-1,(ev->>'permission_id')::uuid,(packet->>'evidence_revision')::integer,(packet->>'approval_ref')::uuid,packet->>'rights_inquiry',packet->>'rationale',packet->>'product_category')
 on conflict(path,source_case,revision) do nothing returning proposals.id into id;
 if id is not null then
  insert into hq_opportunities.case_binding(proposal_id,evidence_digest,approved_until,intake_digest) values(id,packet->>'evidence_digest',valid_until,fp);
 else
  select p.id,b.intake_digest into id,existing from hq_opportunities.proposals p left join hq_opportunities.case_binding b on b.proposal_id=p.id where p.path=packet->>'path' and p.source_case=(packet->>'source_case')::uuid and p.revision=1;
  if existing is distinct from fp then raise exception 'Conflicting case package'; end if;
 end if;
 return id;
end $$;
-- Check the same dataset audience that protects executive reports.
create function hq_opportunities.has_case_audience(p_path text) returns boolean language sql stable security invoker set search_path='' as $$
 select case when p_path='manga_to_anime' then exists(select 1 from hq_warehouse.reading_audience a where a.user_id=auth.uid() and a.valid_until>now())
 when p_path='anime_to_merch' then exists(select 1 from hq_warehouse.department_audience a where a.user_id=auth.uid() and a.dataset='anime_title_viewing_monthly' and a.valid_until>now()) else false end
$$;
create or replace function public.hq_opportunities_for_review() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 perform hq_opportunities.require_executive();
 return (select coalesce(jsonb_agg(to_jsonb(p)||jsonb_build_object('outcome',d.outcome,'reason',d.reason) order by p.submitted_at desc,p.id),'[]'::jsonb)
 from hq_opportunities.proposals p left join hq_opportunities.decisions d on d.proposal_id=p.id
 where hq_opportunities.has_case_audience(p.path) and not exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision));
end $$;
create or replace function public.hq_review_opportunity(p_id uuid,p_outcome text,p_reason text) returns void
language plpgsql security definer set search_path='' as $$
declare p hq_opportunities.proposals;
begin
 perform hq_opportunities.require_executive();
 lock table hq_opportunities.proposals in share mode;
 select * into p from hq_opportunities.proposals x where x.id=p_id and not exists(select 1 from hq_opportunities.proposals n where n.path=x.path and n.source_case=x.source_case and n.revision>x.revision);
 if not found or not hq_opportunities.has_case_audience(p.path) then raise exception 'Proposal unavailable' using errcode='42501'; end if;
 if p_outcome='investigate' and hq_opportunities.case_evidence(p_id) is null then raise exception 'Approved evidence unavailable'; end if;
 insert into hq_opportunities.decisions values(p_id,auth.uid(),p_outcome,trim(p_reason),statement_timestamp()) on conflict(proposal_id) do nothing;
 if not exists(select 1 from hq_opportunities.decisions d where d.proposal_id=p_id and d.reviewer=auth.uid() and d.outcome=p_outcome and d.reason=trim(p_reason)) then raise exception 'Already reviewed'; end if;
end $$;
create function public.hq_case_detail(p_id uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare p hq_opportunities.proposals; ev jsonb;
begin
 perform hq_opportunities.require_executive();
 select * into p from hq_opportunities.proposals x where x.id=p_id;
 if not found or not hq_opportunities.has_case_audience(p.path) then raise insufficient_privilege; end if;
 ev:=hq_opportunities.case_evidence(p_id);
 return (select jsonb_build_object('evidence',ev-'permission_id','decided_at',d.decided_at,'acknowledged_at',a.acknowledged_at,'receipt_recorded_at',a.received_at,'conclusion',r.conclusion,'findings',r.findings,'findings_at',r.recorded_at)
 from hq_opportunities.proposals x left join hq_opportunities.decisions d on d.proposal_id=x.id left join hq_opportunities.receipts a on a.proposal_id=x.id left join hq_opportunities.results r on r.proposal_id=x.id where x.id=p_id);
end $$;
-- Operator export/import. No API role has permission to claim delivery or inject an outcome.
create function hq_opportunities.export_investigation(p_id uuid) returns jsonb language sql stable security invoker set search_path='' as $$
 select jsonb_build_object('hq_case',p.id,'source_case',p.source_case,'revision',p.revision,'path',p.path,'subject_ref',p.subject_ref,'decided_at',d.decided_at,'decision_reason',d.reason,'product_category',p.product_category,'outcome',d.outcome)
 from hq_opportunities.proposals p join hq_opportunities.decisions d on d.proposal_id=p.id
 where p.id=p_id and d.outcome='investigate' and hq_opportunities.case_evidence(p.id) is not null
 and not exists(select 1 from hq_opportunities.proposals n where n.path=p.path and n.source_case=p.source_case and n.revision>p.revision)
$$;
create function hq_opportunities.import_receipt(packet jsonb) returns void language plpgsql security invoker set search_path='' as $$
declare id uuid:=(packet->>'hq_case')::uuid; original jsonb; ack timestamptz:=(packet->>'acknowledged_at')::timestamptz; finished timestamptz:=(packet->>'recorded_at')::timestamptz; fp text;
begin
 if jsonb_typeof(packet) is distinct from 'object' or not(packet ?& array['hq_case','decision_digest','acknowledged_at','conclusion','findings','recorded_at']) or packet-array['hq_case','decision_digest','acknowledged_at','conclusion','findings','recorded_at']<>'{}'::jsonb then raise exception 'Invalid receipt'; end if;
 -- Preserve historical receipt after evidence expiry, but verify it is tied to exact recorded investigate decision.
 select jsonb_build_object('hq_case',p.id,'source_case',p.source_case,'revision',p.revision,'path',p.path,'subject_ref',p.subject_ref,'decided_at',d.decided_at,'decision_reason',d.reason,'product_category',p.product_category,'outcome',d.outcome) into original
 from hq_opportunities.proposals p join hq_opportunities.decisions d on d.proposal_id=p.id join hq_opportunities.case_binding b on b.proposal_id=p.id where p.id=id and d.outcome='investigate';
 fp:=encode(sha256(convert_to(original::text,'UTF8')),'hex');
 if original is null or fp is distinct from packet->>'decision_digest' or ack is null or ack<(original->>'decided_at')::timestamptz or ack>now() then raise exception 'Receipt does not match decision'; end if;
 if packet->>'conclusion' is null then
 if packet->>'findings' is not null or finished is not null then raise exception 'Incomplete result'; end if;
 else
 if finished is null or finished<ack or finished>now() or packet->>'findings' is null then raise exception 'Invalid findings'; end if;
 end if;
 insert into hq_opportunities.receipts(proposal_id,decision_digest,acknowledged_at) values(id,fp,ack) on conflict(proposal_id) do nothing;
 if not exists(select 1 from hq_opportunities.receipts a where a.proposal_id=id and a.decision_digest=fp and a.acknowledged_at=ack) then raise exception 'Conflicting receipt'; end if;
 if packet->>'conclusion' is not null then
 insert into hq_opportunities.results(proposal_id,conclusion,findings,recorded_at) values(id,packet->>'conclusion',packet->>'findings',finished) on conflict(proposal_id) do nothing;
 if not exists(select 1 from hq_opportunities.results r where r.proposal_id=id and r.conclusion=packet->>'conclusion' and r.findings=packet->>'findings' and r.recorded_at=finished) then raise exception 'Conflicting result'; end if;
 end if;
end $$;
revoke all on all functions in schema hq_opportunities from public,anon,authenticated,service_role;
revoke all on function public.hq_opportunities_for_review(),public.hq_review_opportunity(uuid,text,text),public.hq_case_detail(uuid) from public,anon,authenticated,service_role;
grant execute on function public.hq_opportunities_for_review(),public.hq_review_opportunity(uuid,text,text),public.hq_case_detail(uuid) to authenticated;
