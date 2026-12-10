
CREATE OR REPLACE FUNCTION public.hq_job_monitor(p_job text DEFAULT ''::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare allowed text[]:=array['hq-audit-event-exchange','hq-finance-manifest-exchange','hq-owner-finance-exchange','hq-reviewed-department-disposal','hq-reviewed-report-disposal','hq-signed-investigation-exchange','hq-signed-opportunity-source-exchange','hq-signed-outcome-exchange','hq-staff-authority-exchange','stage-approved-department-transfers','hq-technical-incident-detection'];
begin
 perform hq_staff_access.require_role('tech_admin');
 if p_job is null or (p_job<>'' and not p_job=any(allowed)) then raise insufficient_privilege; end if;
 return jsonb_build_object('observed_at',statement_timestamp(),'jobs',coalesce((select jsonb_agg(jsonb_build_object('name',j.jobname,'active',j.active,'schedule',j.schedule,'status',r.status,'started',r.start_time,'ended',r.end_time) order by j.jobname) from cron.job j left join lateral(select status,start_time,end_time from cron.job_run_details d where d.jobid=j.jobid order by runid desc limit 1) r on true where j.jobname=any(allowed)),'[]'::jsonb),'runs',coalesce((select jsonb_agg(to_jsonb(x) order by x.runid desc) from (select d.runid,d.status,d.start_time,d.end_time from cron.job_run_details d join cron.job j on j.jobid=d.jobid where j.jobname=p_job and j.jobname=any(allowed) order by d.runid desc limit 30)x),'[]'::jsonb));
end $function$
;
create function public.hq_staff_inspection() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 perform hq_staff_access.require_role('tech_admin');
 return (select coalesce(jsonb_agg(jsonb_build_object('id',s.user_id,'email',u.email,'role',s.role,'confirmed',u.email_confirmed_at is not null,'assigned_at',s.created_at,'access_status',case when u.deleted_at is not null then 'deleted' when u.banned_until>now() then 'blocked' when u.email_confirmed_at is null then 'unconfirmed' else 'eligible' end,'last_sign_in_at',u.last_sign_in_at) order by s.role,u.email),'[]') from public.staff_roles s join auth.users u on u.id=s.user_id);
end $$;
create function public.hq_access_change_evidence(p_kind text,p_id uuid) returns jsonb language plpgsql stable security definer set search_path='' as $$
declare x record; r hq_authority.route; u jsonb; s jsonb; current_role text; current_active boolean;
begin
 perform hq_staff_access.require_role('tech_admin');
 if p_kind='staff' then
 select q.target,q.desired_role,o.action,o.recorded_at into x from hq_staff_access.request q left join hq_staff_access.outcome o on o.request_id=q.id where q.id=p_id;
 if not found then return null;end if;
 select role into current_role from public.staff_roles where user_id=x.target;
 return jsonb_build_object('recorded_outcome',x.action,'observed_at',statement_timestamp(),'current_role',current_role,'verification',case when x.action is distinct from 'applied' then 'not_applied' when current_role is not distinct from x.desired_role then 'matches' else 'changed' end);
 elsif p_kind='permission' then
 select q.target,q.department,q.scope,q.action,q.valid_until,z.result,z.remote_at into x from hq_authority.request q left join hq_authority.resolution z on z.request_id=q.id where q.id=p_id;
 if not found then return null;end if;
 if x.result is distinct from 'applied' then return jsonb_build_object('recorded_outcome',x.result,'verification','not_applied');end if;
 select * into r from hq_authority.route where department=x.department;
 if not found or r.observed_at is null or r.observed_at<now()-interval '5 minutes' or r.observed_at<x.remote_at or r.failures>0 then return jsonb_build_object('recorded_outcome',x.result,'verification','unverified');end if;
 select value into u from jsonb_array_elements(r.staff) where value->>'id'=x.target::text limit 1;
 if u is null then return jsonb_build_object('recorded_outcome',x.result,'verification','unverified','observed_at',r.observed_at);end if;
 select value into s from jsonb_array_elements(u->'scopes') where value->>'scope'=x.scope limit 1;
 if s is null then return jsonb_build_object('recorded_outcome',x.result,'verification','unverified','observed_at',r.observed_at);end if;
 current_active:=coalesce((s->>'active')::boolean,false) and ((s->>'valid_until') is null or (s->>'valid_until')::timestamptz>now());
 return jsonb_build_object('recorded_outcome',x.result,'observed_at',r.observed_at,'current_active',current_active,'current_until',s->>'valid_until','verification',case when x.action='grant' and x.valid_until<=now() then 'expired' when x.action='grant' and current_active and (s->>'valid_until')::timestamptz is not distinct from x.valid_until then 'matches' when x.action='revoke' and not current_active then 'matches' else 'changed' end);
 else raise exception 'Invalid access request type';end if;
end $$;
revoke all on function public.hq_staff_inspection(),public.hq_access_change_evidence(text,uuid) from public,anon,authenticated;
grant execute on function public.hq_staff_inspection(),public.hq_access_change_evidence(text,uuid) to authenticated;
