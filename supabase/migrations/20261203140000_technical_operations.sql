-- Read-only HQ technical operations. Never expose financial facts, payloads, keys or raw logs.
create function public.hq_technical_operations() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not exists(select 1 from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=auth.uid() and s.role='tech_admin' and u.email_confirmed_at is not null) then raise insufficient_privilege;end if;
 return jsonb_build_object('checked_at',statement_timestamp(),'routes',(
 select coalesce(jsonb_agg(jsonb_build_object('name',x.name,'dataset',x.dataset,'last_success',x.last_success,'failures',x.failures,'state',case when x.last_success is null then 'unverified' when x.last_success<statement_timestamp()-interval '10 minutes' then 'stale' when x.failures>0 then 'retrying' else 'checked' end) order by x.name,x.dataset),'[]'::jsonb)
 from (select 'Proposal intake'::text name,dataset,last_success,failures from hq_opportunities.source_scan union all select 'Investigation delivery',dataset,last_success,failures from hq_opportunities.investigation_scan) x),
 'jobs',(select coalesce(jsonb_agg(jsonb_build_object('name',j.jobname,'active',j.active,'schedule',j.schedule) order by j.jobname),'[]'::jsonb) from cron.job j where j.jobname in ('hq-reviewed-department-disposal','hq-reviewed-report-disposal','hq-signed-investigation-exchange','hq-signed-opportunity-source-exchange','stage-approved-department-transfers')));
end $$;
create function public.hq_technical_staff() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not exists(select 1 from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=auth.uid() and s.role='tech_admin' and u.email_confirmed_at is not null) then raise insufficient_privilege;end if;
 return (select coalesce(jsonb_agg(jsonb_build_object('id',s.user_id,'email',u.email,'role',s.role,'confirmed',u.email_confirmed_at is not null,'assigned_at',s.created_at) order by s.role,u.email),'[]'::jsonb) from public.staff_roles s join auth.users u on u.id=s.user_id);
end $$;
revoke all on function public.hq_technical_operations(),public.hq_technical_staff() from public,anon,authenticated,service_role;
grant execute on function public.hq_technical_operations(),public.hq_technical_staff() to authenticated;
