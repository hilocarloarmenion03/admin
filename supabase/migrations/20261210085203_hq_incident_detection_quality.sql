
alter table hq_technical.incident add column closure_kind text check(closure_kind in ('verified','invalidated'));
create table hq_technical.pending_signal(signal_key text primary key,first_seen timestamptz not null);
alter table hq_technical.pending_signal enable row level security;
revoke all on hq_technical.pending_signal from public,anon,authenticated;
CREATE OR REPLACE FUNCTION hq_technical.signals()
 RETURNS TABLE(signal_key text, department text, title text, state text, evidence_at timestamp with time zone, detail text)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
with routes as (
 select 'proposal' kind,'Proposal intake' title,dataset,last_success,failures,interval '10 minutes' max_age from hq_opportunities.source_scan
 union all select 'investigation','Investigation delivery',dataset,last_success,failures,interval '10 minutes' from hq_opportunities.investigation_scan
 union all select 'permission','Staff permissions',dataset,observed_at,failures,interval '5 minutes' from hq_authority.route
 union all select 'owner','Owner decision delivery',dataset,observed_at,failures,interval '5 minutes' from hq_owner_finance.route
), jobs as (
 select e.name,j.active,j.schedule,r.status,r.start_time,r.end_time
 from unnest(array['hq-audit-event-exchange','hq-finance-manifest-exchange','hq-owner-finance-exchange','hq-reviewed-department-disposal','hq-reviewed-report-disposal','hq-signed-investigation-exchange','hq-signed-opportunity-source-exchange','hq-signed-outcome-exchange','hq-staff-authority-exchange','stage-approved-department-transfers']) e(name)
 left join cron.job j on j.jobname=e.name
 left join lateral(select status,start_time,end_time from cron.job_run_details d where d.jobid=j.jobid order by start_time desc nulls last,runid desc limit 1)r on true
)
select 'route:'||kind||':'||dataset,case when dataset like 'manga_%' then 'manga' when dataset like 'anime_%' then 'anime' when dataset like 'merch_%' then 'merch' else 'other' end,title,
 case when failures>0 then 'exception' when last_success is null then 'unknown' when last_success<statement_timestamp()-max_age then 'exception' else 'ok' end,
 last_success,case when failures>0 then 'Recorded exchange failures' when last_success is null then 'No successful check recorded' when last_success<statement_timestamp()-max_age then 'Last successful check is stale' else 'Recent successful exchange check' end
from routes
union all
select 'audit:'||e.department,e.department,'Audit collection',
 case when r.failures>0 then 'exception' when r.last_success is null then 'unknown' when r.last_success<statement_timestamp()-interval '5 minutes' then 'exception' else 'ok' end,r.last_success,
 case when r.failures>0 then 'Audit collection failures recorded' when r.last_success is null then 'No successful collection recorded' when r.last_success<statement_timestamp()-interval '5 minutes' then 'Last collection is stale' else 'Recent collection response' end
from unnest(array['manga','anime','merch']) e(department) left join loxada_audit.route r using(department)
union all
select 'job:'||name,'hq',name,
 case when active is null then 'unknown' when not active or status='failed' then 'exception'
 when schedule='* * * * *' and (start_time is null or start_time<statement_timestamp()-interval '5 minutes') then 'exception'
 when schedule in ('30 19 * * *','20 19 * * *') and (start_time is null or start_time<statement_timestamp()-interval '25 hours') then 'exception'
 when status='succeeded' then 'ok' else 'unknown' end,
 coalesce(end_time,start_time),
 case when active is null then 'Expected task not configured' when not active then 'Task disabled' when status='failed' then 'Latest scheduler run failed'
 when schedule='* * * * *' and (start_time is null or start_time<statement_timestamp()-interval '5 minutes') then 'Expected run overdue'
 when schedule in ('30 19 * * *','20 19 * * *') and (start_time is null or start_time<statement_timestamp()-interval '25 hours') then 'Daily run overdue'
 when status='succeeded' then 'Latest scheduler run succeeded' else 'Execution result not confirmed' end
from jobs
$function$
;
CREATE OR REPLACE FUNCTION hq_technical.detect()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare s record; k uuid; total integer:=0;
begin
 if not pg_try_advisory_xact_lock(746201015) then return 0;end if;
 delete from hq_technical.pending_signal p where not exists(select 1 from hq_technical.signals() s where s.signal_key=p.signal_key and s.state='exception' and s.detail in ('Expected run overdue','Daily run overdue'));
 for s in select * from hq_technical.signals() where state='exception' loop
 if s.detail in ('Expected run overdue','Daily run overdue') then
 insert into hq_technical.pending_signal(signal_key,first_seen) values(s.signal_key,clock_timestamp()) on conflict do nothing;
 if not exists(select 1 from hq_technical.pending_signal p where p.signal_key=s.signal_key and p.first_seen<=clock_timestamp()-interval '90 seconds') then continue;end if;
 end if;
 select id into k from hq_technical.incident where signal_key=s.signal_key and state<>'resolved' for update;
 if not found then
 insert into hq_technical.incident(signal_key,department,title,last_exception_at) values(s.signal_key,s.department,s.title,clock_timestamp()) returning id into k;
 insert into hq_technical.transition(incident_id,state,note,observed_state,observed_at) values(k,'open',s.detail,s.state,coalesce(s.evidence_at,statement_timestamp()));
 total:=total+1;
 else
 update hq_technical.incident set last_exception_at=clock_timestamp() where id=k;
 end if;
 end loop;
 return total;
end $function$
;
CREATE OR REPLACE FUNCTION public.hq_technical_incidents(p_state text DEFAULT 'active'::text, p_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 perform hq_staff_access.require_role('tech_admin');
 if p_state not in ('active','resolved') then raise exception 'Invalid incident filter';end if;
 return jsonb_build_object('observed_at',statement_timestamp(),
 'signals',(select coalesce(jsonb_agg(to_jsonb(s) order by department,title,signal_key),'[]'::jsonb) from hq_technical.signals() s),
 'incidents',(select coalesce(jsonb_agg(to_jsonb(x) order by detected_at desc),'[]'::jsonb) from (select i.id,i.signal_key,i.department,i.title,i.state,i.detected_at,i.last_exception_at,i.updated_at,i.resolved_at,i.assigned_to,i.closure_kind from hq_technical.incident i where (p_state='active' and i.state<>'resolved') or (p_state='resolved' and i.state='resolved') order by detected_at desc limit 100)x),
 'selected',(select to_jsonb(i) from hq_technical.incident i where id=p_id),
 'history',(select coalesce(jsonb_agg(to_jsonb(x) order by recorded_at desc),'[]'::jsonb) from (select t.id,t.actor_id,t.from_state,t.state,t.note,t.observed_state,t.observed_at,t.recorded_at from hq_technical.transition t where incident_id=p_id order by recorded_at desc limit 100)x));
end $function$
;
CREATE OR REPLACE FUNCTION public.hq_technical_incident_act(p_id uuid, p_expected text, p_action text, p_note text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare actor uuid; i hq_technical.incident; s record; next_state text;
begin
 actor:=hq_staff_access.require_role('tech_admin');
 if p_note is null or length(btrim(p_note))<5 or length(p_note)>500 then raise exception 'Provide a concise work note';end if;
 select * into strict i from hq_technical.incident where id=p_id for update;
 if i.state<>p_expected or i.state='resolved' then raise exception 'Incident changed';end if;
 select * into s from hq_technical.signals() where signal_key=i.signal_key;
 if p_action='investigate' and i.state in ('open','escalated') then next_state:='investigating';
 elsif p_action='escalate' and i.state in ('open','investigating','verifying') then next_state:='escalated';
 elsif p_action='verify' and i.state in ('investigating','escalated') then next_state:='verifying';
 elsif p_action='reopen' and i.state='verifying' then next_state:='investigating';
 elsif p_action='resolve' and i.state='verifying' then
 if s.state is distinct from 'ok' or s.evidence_at is null or s.evidence_at<=i.updated_at or s.evidence_at<=i.last_exception_at then raise exception 'Fresh successful evidence after verification began is required';end if;
 next_state:='resolved';
 else raise exception 'Invalid incident transition';end if;
 update hq_technical.incident set state=next_state,closure_kind=case when next_state='resolved' then 'verified' else null end,assigned_to=actor,updated_at=clock_timestamp(),resolved_at=case when next_state='resolved' then clock_timestamp() else null end where id=i.id;
 insert into hq_technical.transition(incident_id,actor_id,from_state,state,note,observed_state,observed_at) values(i.id,actor,i.state,next_state,btrim(p_note),coalesce(s.state,'unknown'),coalesce(s.evidence_at,statement_timestamp()));
 return next_state;
end $function$
;
-- Keep the original detection record, distinguish disproved overdue signals from recovery.
with disproved as (
 select i.id,max(d.end_time) evidence_at
 from hq_technical.incident i join hq_technical.transition t on t.incident_id=i.id and t.state='open' and t.note='Expected run overdue'
 join cron.job j on i.signal_key='job:'||j.jobname
 join cron.job_run_details d on d.jobid=j.jobid and d.status='succeeded' and d.start_time>=i.detected_at-interval '3 minutes' and d.end_time<=i.detected_at
 where i.state='open' and i.assigned_to is null
 group by i.id
), closed as (
 update hq_technical.incident i set state='resolved',closure_kind='invalidated',resolved_at=clock_timestamp(),updated_at=clock_timestamp()
 from disproved d where i.id=d.id returning i.id,d.evidence_at
)
insert into hq_technical.transition(incident_id,from_state,state,note,observed_state,observed_at)
select id,'open','resolved','Overdue detection invalidated: scheduler history contains a successful run before the alert. No service recovery claimed.','ok',evidence_at from closed;
