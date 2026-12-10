
create function public.hq_job_monitor(p_job text default '') returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare allowed text[]:=array['hq-audit-event-exchange','hq-finance-manifest-exchange','hq-owner-finance-exchange','hq-reviewed-department-disposal','hq-reviewed-report-disposal','hq-signed-investigation-exchange','hq-signed-opportunity-source-exchange','hq-signed-outcome-exchange','hq-staff-authority-exchange','stage-approved-department-transfers'];
begin
 perform hq_staff_access.require_role('tech_admin');
 if p_job is null or (p_job<>'' and not p_job=any(allowed)) then raise insufficient_privilege; end if;
 return jsonb_build_object('observed_at',statement_timestamp(),'jobs',coalesce((select jsonb_agg(jsonb_build_object('name',j.jobname,'active',j.active,'schedule',j.schedule,'status',r.status,'started',r.start_time,'ended',r.end_time) order by j.jobname) from cron.job j left join lateral(select status,start_time,end_time from cron.job_run_details d where d.jobid=j.jobid order by runid desc limit 1) r on true where j.jobname=any(allowed)),'[]'::jsonb),'runs',coalesce((select jsonb_agg(to_jsonb(x) order by x.runid desc) from (select d.runid,d.status,d.start_time,d.end_time from cron.job_run_details d join cron.job j on j.jobid=d.jobid where j.jobname=p_job and j.jobname=any(allowed) order by d.runid desc limit 30)x),'[]'::jsonb));
end $$;
revoke all on function public.hq_job_monitor(text) from public,anon,authenticated;
grant execute on function public.hq_job_monitor(text) to authenticated;

create function public.hq_audit_read_v2(p_department text,p_role text,p_actor text,p_resource text,p_operation text,p_days integer,p_category text,p_before_at timestamptz default null,p_before_department text default null,p_before_id uuid default null,p_record_department text default null,p_record_id uuid default null) returns jsonb
language plpgsql stable security definer set search_path='' as $$
declare result jsonb;
begin
 perform hq_staff_access.require_role('tech_admin');
 if p_department not in ('all','hq','manga','anime','merch') or p_days not in (1,7,30,90) or length(p_actor)>120 or length(p_resource)>100 or length(p_role)>80 or p_operation not in ('','INSERT','UPDATE','DELETE') or p_category not in ('all','people','unattributed') or (p_before_at is not null and (p_before_department is null or p_before_id is null)) then raise exception 'Invalid audit filter';end if;
 with combined as (
 select 'hq'::text department,id,occurred_at,actor_id,actor_role,resource,operation,target_id,previous_state,new_state from loxada_audit.event where occurred_at>=now()-make_interval(days=>p_days) or (p_record_department='hq' and id=p_record_id)
 union all select department,id,occurred_at,actor_id,actor_role,resource,operation,target_id,previous_state,new_state from loxada_audit.remote_event where occurred_at>=now()-make_interval(days=>p_days) or (department=p_record_department and id=p_record_id)
 ), identities as (
 select 'hq'::text department,s.user_id::text actor_key,u.email::text label from public.staff_roles s join auth.users u on u.id=s.user_id
 union all select r.department,x->>'id',x->>'email' from hq_authority.route r cross join lateral jsonb_array_elements(case when jsonb_typeof(r.staff)='array' then r.staff else '[]'::jsonb end) x where r.observed_at>now()-interval '5 minutes'
 ), enriched as (
 select c.*,i.label actor_label from combined c left join lateral (select label from identities i where i.department=c.department and i.actor_key=c.actor_id::text limit 1)i on true
 ), matched as (
 select * from enriched c where (p_department='all' or c.department=p_department) and (p_role='' or c.actor_role=p_role) and (p_actor='' or c.actor_id::text=p_actor or position(lower(p_actor) in lower(coalesce(c.actor_label,'')))>0) and (p_resource='' or position(lower(p_resource) in lower(c.resource))>0) and (p_operation='' or c.operation=p_operation) and (p_category='all' or (p_category='people' and c.actor_id is not null) or (p_category='unattributed' and c.actor_id is null)) and c.occurred_at>=now()-make_interval(days=>p_days)
 ), page as (
 select * from matched where p_before_at is null or (occurred_at,department,id)<(p_before_at,p_before_department,p_before_id) order by occurred_at desc,department desc,id desc limit 101
 )
 select jsonb_build_object('events',coalesce((select jsonb_agg(to_jsonb(x) order by occurred_at desc,department desc,id desc) from (select * from page order by occurred_at desc,department desc,id desc limit 100)x),'[]'::jsonb),'has_more',(select count(*)>100 from page),'selected',(select to_jsonb(e) from enriched e where e.department=p_record_department and e.id=p_record_id limit 1),'routes',(select coalesce(jsonb_agg(jsonb_build_object('department',department,'last_success',last_success,'failures',failures)),'[]') from loxada_audit.route),'observed_at',statement_timestamp()) into result;
 return result;
end $$;
revoke all on function public.hq_audit_read_v2(text,text,text,text,text,integer,text,timestamptz,text,uuid,text,uuid) from public,anon,authenticated;
grant execute on function public.hq_audit_read_v2(text,text,text,text,text,integer,text,timestamptz,text,uuid,text,uuid) to authenticated;
