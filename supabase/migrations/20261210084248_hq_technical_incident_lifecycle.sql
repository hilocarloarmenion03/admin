
create schema hq_technical;
revoke all on schema hq_technical from public,anon,authenticated;
create table hq_technical.incident(
 id uuid primary key default gen_random_uuid(),
 signal_key text not null,
 department text not null check(department in ('hq','manga','anime','merch','other')),
 title text not null,
 state text not null default 'open' check(state in ('open','investigating','escalated','verifying','resolved')),
 detected_at timestamptz not null default clock_timestamp(),
 last_exception_at timestamptz not null,
 assigned_to uuid,
 updated_at timestamptz not null default clock_timestamp(),
 resolved_at timestamptz,
 check((state='resolved')=(resolved_at is not null))
);
create unique index technical_one_open_signal on hq_technical.incident(signal_key) where state<>'resolved';
create index technical_incident_state on hq_technical.incident(state,detected_at desc);
create table hq_technical.transition(
 id uuid primary key default gen_random_uuid(),
 incident_id uuid not null references hq_technical.incident(id),
 actor_id uuid,
 from_state text,
 state text not null,
 note text not null check(length(note)<=500),
 observed_state text not null,
 observed_at timestamptz not null,
 recorded_at timestamptz not null default clock_timestamp()
);
create index technical_transition_history on hq_technical.transition(incident_id,recorded_at desc);
alter table hq_technical.incident enable row level security;
alter table hq_technical.transition enable row level security;
revoke all on all tables in schema hq_technical from public,anon,authenticated;
create trigger loxada_audit_change after insert or update or delete on hq_technical.incident for each row execute function loxada_audit.capture();
create trigger loxada_audit_change after insert or update or delete on hq_technical.transition for each row execute function loxada_audit.capture();

create function hq_technical.signals() returns table(signal_key text,department text,title text,state text,evidence_at timestamptz,detail text)
language sql stable set search_path='' as $$
with routes as (
 select 'proposal' kind,'Proposal intake' title,dataset,last_success,failures,interval '10 minutes' max_age from hq_opportunities.source_scan
 union all select 'investigation','Investigation delivery',dataset,last_success,failures,interval '10 minutes' from hq_opportunities.investigation_scan
 union all select 'permission','Staff permissions',dataset,observed_at,failures,interval '5 minutes' from hq_authority.route
 union all select 'owner','Owner decision delivery',dataset,observed_at,failures,interval '5 minutes' from hq_owner_finance.route
), jobs as (
 select e.name,j.active,j.schedule,r.status,r.start_time,r.end_time
 from unnest(array['hq-audit-event-exchange','hq-finance-manifest-exchange','hq-owner-finance-exchange','hq-reviewed-department-disposal','hq-reviewed-report-disposal','hq-signed-investigation-exchange','hq-signed-opportunity-source-exchange','hq-signed-outcome-exchange','hq-staff-authority-exchange','stage-approved-department-transfers']) e(name)
 left join cron.job j on j.jobname=e.name
 left join lateral(select status,start_time,end_time from cron.job_run_details d where d.jobid=j.jobid order by runid desc limit 1)r on true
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
 when schedule='* * * * *' and (start_time is null or start_time<statement_timestamp()-interval '3 minutes') then 'exception'
 when schedule in ('30 19 * * *','20 19 * * *') and (start_time is null or start_time<statement_timestamp()-interval '25 hours') then 'exception'
 when status='succeeded' then 'ok' else 'unknown' end,
 coalesce(end_time,start_time),
 case when active is null then 'Expected task not configured' when not active then 'Task disabled' when status='failed' then 'Latest scheduler run failed'
 when schedule='* * * * *' and (start_time is null or start_time<statement_timestamp()-interval '3 minutes') then 'Expected run overdue'
 when schedule in ('30 19 * * *','20 19 * * *') and (start_time is null or start_time<statement_timestamp()-interval '25 hours') then 'Daily run overdue'
 when status='succeeded' then 'Latest scheduler run succeeded' else 'Execution result not confirmed' end
from jobs
$$;
revoke all on function hq_technical.signals() from public,anon,authenticated;
create function hq_technical.detect() returns integer language plpgsql set search_path='' as $$
declare s record; k uuid; total integer:=0;
begin
 if not pg_try_advisory_xact_lock(746201015) then return 0;end if;
 for s in select * from hq_technical.signals() where state='exception' loop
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
end $$;
revoke all on function hq_technical.detect() from public,anon,authenticated;

create function public.hq_technical_incidents(p_state text default 'active',p_id uuid default null) returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
 perform hq_staff_access.require_role('tech_admin');
 if p_state not in ('active','resolved') then raise exception 'Invalid incident filter';end if;
 return jsonb_build_object('observed_at',statement_timestamp(),
 'signals',(select coalesce(jsonb_agg(to_jsonb(s) order by department,title,signal_key),'[]'::jsonb) from hq_technical.signals() s),
 'incidents',(select coalesce(jsonb_agg(to_jsonb(x) order by detected_at desc),'[]'::jsonb) from (select i.id,i.signal_key,i.department,i.title,i.state,i.detected_at,i.last_exception_at,i.updated_at,i.resolved_at,i.assigned_to from hq_technical.incident i where (p_state='active' and i.state<>'resolved') or (p_state='resolved' and i.state='resolved') order by detected_at desc limit 100)x),
 'selected',(select to_jsonb(i) from hq_technical.incident i where id=p_id),
 'history',(select coalesce(jsonb_agg(to_jsonb(x) order by recorded_at desc),'[]'::jsonb) from (select t.id,t.actor_id,t.from_state,t.state,t.note,t.observed_state,t.observed_at,t.recorded_at from hq_technical.transition t where incident_id=p_id order by recorded_at desc limit 100)x));
end $$;
create function public.hq_technical_incident_scan() returns integer language plpgsql security definer set search_path='' as $$
begin perform hq_staff_access.require_role('tech_admin');return hq_technical.detect();end $$;
create function public.hq_technical_incident_act(p_id uuid,p_expected text,p_action text,p_note text) returns text
language plpgsql security definer set search_path='' as $$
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
 update hq_technical.incident set state=next_state,assigned_to=actor,updated_at=clock_timestamp(),resolved_at=case when next_state='resolved' then clock_timestamp() else null end where id=i.id;
 insert into hq_technical.transition(incident_id,actor_id,from_state,state,note,observed_state,observed_at) values(i.id,actor,i.state,next_state,btrim(p_note),coalesce(s.state,'unknown'),coalesce(s.evidence_at,statement_timestamp()));
 return next_state;
end $$;
revoke all on function public.hq_technical_incidents(text,uuid),public.hq_technical_incident_scan(),public.hq_technical_incident_act(uuid,text,text,text) from public,anon,authenticated;
grant execute on function public.hq_technical_incidents(text,uuid),public.hq_technical_incident_scan(),public.hq_technical_incident_act(uuid,text,text,text) to authenticated;
select cron.schedule('hq-technical-incident-detection','*/2 * * * *','select hq_technical.detect()');
select hq_technical.detect();
