create or replace function public.hq_owner_budget(p_id uuid,p_department text,p_related text,p_label text,p_ceiling bigint,p_reference text,p_until timestamptz) returns uuid language plpgsql security definer set search_path='' set timezone='UTC' as $$
declare actor_id uuid:=auth.uid();m jsonb;body jsonb;
begin
 m:=hq_owner_finance.current_mandate(actor_id);if m is null then raise insufficient_privilege;end if;
 if p_id is null or p_department is null or p_department not in ('anime','merch') or p_ceiling is null or p_ceiling not between 1 and 100000000000 or length(btrim(coalesce(p_related,''))) not between 1 and 200 or length(btrim(coalesce(p_label,''))) not between 1 and 160 or length(btrim(coalesce(p_reference,''))) not between 1 and 200 or p_until is null or p_until<=now()+interval '10 minutes' or p_until>now()+interval '90 days' or p_until>(m->>'valid_until')::timestamptz then raise exception 'Invalid budget authorization';end if;
 perform pg_advisory_xact_lock(395226,41);
 perform 1 from hq_owner_finance.route where department=p_department for update;
 if exists(select 1 from hq_owner_finance.command c left join hq_owner_finance.receipt z on z.command_id=c.id where c.kind='budget' and c.packet->>'related_ref'=btrim(p_related) and z.result is distinct from 'rejected') then raise exception 'Existing related budget; amendments require review';end if;
 body:=jsonb_build_object('id',p_id,'kind','budget','apply_by',least(now()+interval '10 minutes',(m->>'valid_until')::timestamptz),'owner_id',actor_id,'owner_ref',m->>'identity_ref','decision_ref',btrim(p_reference),'valid_until',p_until,'related_ref',btrim(p_related),'label',btrim(p_label),'ceiling',p_ceiling);
 insert into hq_owner_finance.command(id,department,kind,owner_id,mandate_digest,packet,digest) values(p_id,p_department,'budget',actor_id,hq_owner_finance.digest(m),body,hq_owner_finance.digest(body));return p_id;
end $$;

create or replace function public.hq_technical_operations() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not exists(select 1 from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=auth.uid() and s.role='tech_admin' and u.email_confirmed_at is not null) then raise insufficient_privilege;end if;
 return jsonb_build_object('checked_at',statement_timestamp(),'routes',(
 select coalesce(jsonb_agg(jsonb_build_object('name',x.name,'dataset',x.dataset,'last_success',x.last_success,'failures',x.failures,'state',case when x.last_success is null then 'unverified' when x.last_success<statement_timestamp()-x.max_age then 'stale' when x.failures>0 then 'retrying' else 'checked' end) order by x.name,x.dataset),'[]'::jsonb)
 from (select 'Proposal intake'::text name,dataset,last_success,failures,interval '10 minutes' max_age from hq_opportunities.source_scan
 union all select 'Investigation delivery',dataset,last_success,failures,interval '10 minutes' from hq_opportunities.investigation_scan
 union all select 'Staff permissions',dataset,observed_at,failures,interval '5 minutes' from hq_authority.route
 union all select 'Owner financial decisions',dataset,observed_at,failures,interval '5 minutes' from hq_owner_finance.route) x),
 'jobs',(select coalesce(jsonb_agg(jsonb_build_object('name',j.jobname,'active',j.active,'schedule',j.schedule) order by j.jobname),'[]'::jsonb) from cron.job j where j.jobname in ('hq-reviewed-department-disposal','hq-reviewed-report-disposal','hq-signed-investigation-exchange','hq-signed-opportunity-source-exchange','stage-approved-department-transfers','hq-staff-authority-exchange','hq-owner-finance-exchange')));
end $$;
revoke all on function public.hq_technical_operations(),public.hq_owner_budget(uuid,text,text,text,bigint,text,timestamptz) from public,anon,service_role;
grant execute on function public.hq_technical_operations(),public.hq_owner_budget(uuid,text,text,text,bigint,text,timestamptz) to authenticated;
