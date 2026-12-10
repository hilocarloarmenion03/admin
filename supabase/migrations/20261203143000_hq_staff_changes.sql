-- HQ staff assignment lifecycle. No automatic assignment or authentication identity creation.
create schema hq_staff_access;
revoke all on schema hq_staff_access from public,anon,authenticated,service_role;
create table hq_staff_access.candidate(
 user_id uuid primary key references auth.users(id), verification_ref text not null check(length(btrim(verification_ref)) between 1 and 200),
 verified_at timestamptz not null default statement_timestamp(), expires_at timestamptz not null, used_at timestamptz,
 check(expires_at>verified_at)
);
create table hq_staff_access.request(
 id uuid primary key, target uuid not null references auth.users(id), expected_role text check(expected_role in ('executive','tech_admin')),
 expected_since timestamptz, desired_role text check(desired_role='tech_admin'),
 reason text not null check(length(btrim(reason)) between 1 and 400),
 authority_ref text not null check(length(btrim(authority_ref)) between 1 and 200),
 requested_by uuid not null, requested_at timestamptz not null default statement_timestamp(),
 expires_at timestamptz not null, check(expires_at>requested_at), check(target<>requested_by),
 check((expected_role is null)=(expected_since is null)),check((expected_role is null and desired_role is not distinct from 'tech_admin') or (expected_role is not null and desired_role is null))
);
create table hq_staff_access.outcome(
 request_id uuid primary key references hq_staff_access.request,
 actor uuid not null, action text not null check(action in ('applied','cancelled')),
 recorded_at timestamptz not null default statement_timestamp(), prior_delegations jsonb not null default '{}'::jsonb
);
alter table hq_staff_access.candidate enable row level security;
alter table hq_staff_access.request enable row level security;
alter table hq_staff_access.outcome enable row level security;
revoke all on all tables in schema hq_staff_access from public,anon,authenticated,service_role;
create function hq_staff_access.require_role(p_role text) returns uuid language plpgsql security invoker set search_path='' as $$
declare actor uuid:=auth.uid();
begin
 if actor is null or not exists(select 1 from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=actor and s.role=p_role and u.email_confirmed_at is not null) then raise insufficient_privilege;end if;
 return actor;
end $$;
create function public.hq_staff_change_options() returns jsonb language plpgsql stable security definer set search_path='' as $$
declare actor uuid;
begin
 actor:=hq_staff_access.require_role('executive');
 return (select coalesce(jsonb_agg(jsonb_build_object('id',x.id,'email',x.email,'role',x.role) order by x.email),'[]'::jsonb)
 from (select u.id,u.email,s.role from public.staff_roles s join auth.users u on u.id=s.user_id where u.id<>actor
 union all select u.id,u.email,null::text from hq_staff_access.candidate c join auth.users u on u.id=c.user_id where u.id<>actor and u.email_confirmed_at is not null and c.used_at is null and c.expires_at>now() and not exists(select 1 from public.staff_roles s where s.user_id=u.id)) x);
end $$;
create function public.hq_request_staff_change(p_id uuid,p_target uuid,p_action text,p_reason text,p_authority text) returns uuid
language plpgsql security definer set search_path='' as $$
declare actor uuid; s public.staff_roles; old hq_staff_access.request; desired text;
begin
 perform pg_advisory_xact_lock(395226,1);
 actor:=hq_staff_access.require_role('executive');
 if p_id is null or p_target is null or p_target=actor or (p_action is null or p_action not in ('assign_technical','revoke')) or length(btrim(coalesce(p_reason,''))) not between 1 and 400 or length(btrim(coalesce(p_authority,''))) not between 1 and 200 then raise exception 'Invalid request';end if;
 desired:=case when p_action='assign_technical' then 'tech_admin' end;
 select * into old from hq_staff_access.request where id=p_id;
 if found then
 if old.requested_by=actor and old.target=p_target and old.desired_role is not distinct from desired and old.reason=btrim(p_reason) and old.authority_ref=btrim(p_authority) then return p_id;end if;raise exception 'Conflicting request';end if;
 select * into s from public.staff_roles where user_id=p_target;
 if p_action='revoke' and s.user_id is null then raise exception 'Assignment unavailable';end if;
 if p_action='assign_technical' and (s.user_id is not null or not exists(select 1 from hq_staff_access.candidate c join auth.users u on u.id=c.user_id where c.user_id=p_target and c.used_at is null and c.expires_at>now() and u.email_confirmed_at is not null)) then raise exception 'Verified onboarding required';end if;
 if exists(select 1 from hq_staff_access.request x where x.target=p_target and x.expires_at>now() and not exists(select 1 from hq_staff_access.outcome o where o.request_id=x.id)) then raise exception 'Pending change exists';end if;
 insert into hq_staff_access.request(id,target,expected_role,expected_since,desired_role,reason,authority_ref,requested_by,expires_at)
 values(p_id,p_target,s.role,s.created_at,desired,btrim(p_reason),btrim(p_authority),actor,statement_timestamp()+interval '48 hours');
 return p_id;
end $$;
create function public.hq_staff_change_queue() returns jsonb language plpgsql stable security definer set search_path='' as $$
declare actor uuid:=auth.uid(); role_name text;
begin
 select s.role into role_name from public.staff_roles s join auth.users u on u.id=s.user_id where s.user_id=actor and u.email_confirmed_at is not null;
 if role_name is null or role_name not in ('executive','tech_admin') then raise insufficient_privilege;end if;
 return (select coalesce(jsonb_agg(jsonb_build_object('id',x.id,'target_email',u.email,'expected_role',x.expected_role,'desired_role',x.desired_role,'reason',x.reason,'authority_ref',x.authority_ref,'requested_at',x.requested_at,'expires_at',x.expires_at,'requested_by',a.email,'state',coalesce(o.action,case when x.expires_at<=now() then 'expired' else 'pending' end),'recorded_at',o.recorded_at,'can_act',case when role_name='executive' then x.requested_by=actor else x.target<>actor and x.requested_by<>actor end) order by x.requested_at desc),'[]'::jsonb)
 from (select * from hq_staff_access.request order by requested_at desc limit 100) x join auth.users u on u.id=x.target left join auth.users a on a.id=x.requested_by left join hq_staff_access.outcome o on o.request_id=x.id);
end $$;
create function public.hq_apply_staff_change(p_id uuid,p_action text) returns text language plpgsql security definer set search_path='' as $$
declare actor uuid; q hq_staff_access.request; s public.staff_roles; o hq_staff_access.outcome; snapshot jsonb;
begin
 if p_action is null or p_action not in ('apply','cancel') then raise exception 'Invalid action';end if;
 perform pg_advisory_xact_lock(395226,1);
 actor:=hq_staff_access.require_role(case when p_action='apply' then 'tech_admin' else 'executive' end);
 select * into q from hq_staff_access.request where id=p_id for update;
 if not found or q.target=actor or (p_action='cancel' and q.requested_by<>actor) or (p_action='apply' and q.requested_by=actor) then raise insufficient_privilege;end if;
 select * into o from hq_staff_access.outcome where request_id=p_id;
 if found then
 if o.actor=actor and o.action=(case when p_action='apply' then 'applied' else 'cancelled' end) then return o.action;end if;
 raise exception 'Request already resolved';end if;
 if p_action='cancel' then insert into hq_staff_access.outcome(request_id,actor,action) values(p_id,actor,'cancelled');return 'cancelled';end if;
 if q.expires_at<=now() or not exists(select 1 from public.staff_roles a join auth.users u on u.id=a.user_id where a.user_id=q.requested_by and a.role='executive' and u.email_confirmed_at is not null) then raise exception 'Authorization no longer current';end if;
 lock table public.staff_roles in share row exclusive mode;
 select * into s from public.staff_roles where user_id=q.target;
 if s.role is distinct from q.expected_role or s.created_at is distinct from q.expected_since then raise exception 'Assignment changed';end if;
 if q.desired_role='tech_admin' then
 if not exists(select 1 from hq_staff_access.candidate c join auth.users u on u.id=c.user_id where c.user_id=q.target and c.used_at is null and c.expires_at>now() and u.email_confirmed_at is not null) then raise exception 'Verified onboarding required';end if;
 -- No resurrection of preexisting data-audience or finance grants.
 if exists(select 1 from hq_warehouse.reading_audience where user_id=q.target) or exists(select 1 from hq_warehouse.department_audience where user_id=q.target) or exists(select 1 from hq_warehouse.finance_operator where user_id=q.target) then raise exception 'Review old delegations first';end if;
 insert into public.staff_roles(user_id,role) values(q.target,'tech_admin');
 update hq_staff_access.candidate set used_at=statement_timestamp() where user_id=q.target;
 else
 if not exists(select 1 from public.staff_roles a join auth.users u on u.id=a.user_id where a.role=q.expected_role and a.user_id<>q.target and u.email_confirmed_at is not null) then raise exception 'Last verified role holder';end if;
 snapshot:=jsonb_build_object('reading',coalesce((select jsonb_agg(to_jsonb(a)) from hq_warehouse.reading_audience a where a.user_id=q.target),'[]'::jsonb),'department',coalesce((select jsonb_agg(to_jsonb(a)) from hq_warehouse.department_audience a where a.user_id=q.target),'[]'::jsonb),'finance',coalesce((select jsonb_agg(to_jsonb(a)) from hq_warehouse.finance_operator a where a.user_id=q.target),'[]'::jsonb));
 delete from hq_warehouse.reading_audience where user_id=q.target;
 delete from hq_warehouse.department_audience where user_id=q.target;
 delete from hq_warehouse.finance_operator where user_id=q.target;
 delete from public.staff_roles where user_id=q.target;
 end if;
 insert into hq_staff_access.outcome(request_id,actor,action,prior_delegations) values(p_id,actor,'applied',coalesce(snapshot,'{}'::jsonb));
 return 'applied';
end $$;
revoke all on all functions in schema hq_staff_access from public,anon,authenticated,service_role;
revoke all on function public.hq_staff_change_options(),public.hq_request_staff_change(uuid,uuid,text,text,text),public.hq_staff_change_queue(),public.hq_apply_staff_change(uuid,text) from public,anon,authenticated,service_role;
grant execute on function public.hq_staff_change_options(),public.hq_request_staff_change(uuid,uuid,text,text,text),public.hq_staff_change_queue(),public.hq_apply_staff_change(uuid,text) to authenticated;
