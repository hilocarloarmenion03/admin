-- Provision only against independently verified operator and source decisions.
create table hq_warehouse.finance_operator (
  user_id uuid not null references auth.users on delete cascade,
  dataset text not null check(dataset in ('manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly')),
  delegation_reference text not null check(length(trim(delegation_reference)) between 1 and 160),
  valid_from timestamptz not null,
  valid_until timestamptz not null check(valid_until>valid_from),
  primary key(user_id,dataset)
);
create table hq_warehouse.finance_release_scope (
  permission_id uuid primary key references hq_warehouse.export_permission,
  dataset text not null references hq_warehouse.transfer_route,
  period date not null check(extract(day from period)=1),
  revision integer not null check(revision>0),
  content_digest text not null check(content_digest ~ '^[a-f0-9]{64}$'),
  check(dataset in ('manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly'))
);
create table hq_warehouse.finance_operator_action (
  occurred_at timestamptz not null default statement_timestamp(),
  user_id uuid not null,
  permission_id uuid not null,
  operation text not null,
  outcome text not null
);
create function hq_warehouse.finance_operator_datasets() returns setof text
language sql stable security definer set search_path='' as $$
 select fo.dataset from hq_warehouse.finance_operator fo
 join public.staff_roles s on s.user_id=fo.user_id and s.role='tech_admin'
 join auth.users u on u.id=s.user_id and u.email_confirmed_at is not null
 where fo.user_id=(select auth.uid()) and now()>=fo.valid_from and now()<fo.valid_until
$$;
create function public.hq_finance_operator_access() returns boolean language sql stable security invoker set search_path='' as $$
 select exists(select from hq_warehouse.finance_operator_datasets())
$$;

create function hq_warehouse.finance_release_workspace() returns jsonb language plpgsql stable security definer set search_path='' as $$
begin
 if not exists(select from hq_warehouse.finance_operator_datasets())
 then raise exception 'Finance publication delegation required' using errcode='42501'; end if;
 return (
   select coalesce(jsonb_agg(jsonb_build_object('id',s.permission_id,'dataset',s.dataset,'period',s.period,'revision',s.revision,
     'state',case when held.active then 'held' when b.published_at is not null then 'published'
       when b.permission_id is not null then 'staged' when q.state='staged' then 'held'
       else coalesce(q.state,'ready') end,
     'source_through',b.through_time,'valid_until',p.valid_until)
     order by s.period desc,s.dataset,s.revision desc),'[]'::jsonb)
   from hq_warehouse.finance_release_scope s
   join hq_warehouse.export_permission p using(permission_id)
   left join hq_warehouse.department_batch b on b.permission_id=s.permission_id and b.dataset=s.dataset
     and b.period=s.period and b.revision=s.revision and b.content_digest=s.content_digest
   left join hq_warehouse.transfer_queue q on q.permission_id=s.permission_id
   cross join lateral (select exists(select from hq_warehouse.department_hold h where h.dataset=s.dataset and h.period=s.period
     and (h.revision is null or h.revision=s.revision) and h.released_at is null) as active) held
   where s.dataset in(select hq_warehouse.finance_operator_datasets())
     and s.content_digest=p.content_digest and p.revoked_at is null and now()>=p.valid_from and now()<p.valid_until
     and now()>=hq_warehouse.period_end(s.dataset,s.period) at time zone 'Asia/Manila'
     and now()<(hq_warehouse.period_end(s.dataset,s.period)+interval '24 months') at time zone 'Asia/Manila'
 );
end $$;

create function hq_warehouse.act_on_finance_release(p_id uuid,p_action text) returns text
language plpgsql security definer set search_path='' as $$
declare
 s hq_warehouse.finance_release_scope;
 p hq_warehouse.export_permission;
 result text := 'held';
begin
 -- Recheck current delegation and packet permission inside the transaction.
 select rs.* into s from hq_warehouse.finance_release_scope rs
 join hq_warehouse.finance_operator fo on fo.dataset=rs.dataset and fo.user_id=(select auth.uid())
 join public.staff_roles staff on staff.user_id=fo.user_id and staff.role='tech_admin'
 join auth.users u on u.id=fo.user_id and u.email_confirmed_at is not null
 where rs.permission_id=p_id and now()>=fo.valid_from and now()<fo.valid_until for share of rs,fo,staff;
 if not found then raise exception 'Finance publication delegation required' using errcode='42501'; end if;
 if p_action not in ('stage','publish') or p_action is null then raise exception 'Invalid action'; end if;
 select * into p from hq_warehouse.export_permission where permission_id=s.permission_id for share;
 if p.revoked_at is not null or now()<p.valid_from or now()>=p.valid_until or p.content_digest<>s.content_digest
   or now()<hq_warehouse.period_end(s.dataset,s.period) at time zone 'Asia/Manila'
   or now()>=(hq_warehouse.period_end(s.dataset,s.period)+interval '24 months') at time zone 'Asia/Manila'
 then raise exception 'Permission unavailable' using errcode='42501'; end if;
 lock table hq_warehouse.department_hold in share mode;
 perform pg_advisory_xact_lock(hashtext(s.dataset),s.period-date '2000-01-01');
 if not exists(select from hq_warehouse.department_hold h where h.dataset=s.dataset and h.period=s.period
   and (h.revision is null or h.revision=s.revision) and h.released_at is null) then
   if p_action='stage' then
     insert into hq_warehouse.transfer_queue(permission_id,dataset,period,revision)
       values(s.permission_id,s.dataset,s.period,s.revision) on conflict(permission_id) do nothing;
     select q.state into result from hq_warehouse.transfer_queue q where q.permission_id=s.permission_id
       and q.dataset=s.dataset and q.period=s.period and q.revision=s.revision;
     result:=coalesce(result,'held');
   elsif exists(select from hq_warehouse.department_batch b where b.permission_id=s.permission_id and b.dataset=s.dataset
     and b.period=s.period and b.revision=s.revision and b.content_digest=s.content_digest)
   then result:=hq_warehouse.publish_department(s.dataset,s.period,s.revision);
   end if;
 end if;
 insert into hq_warehouse.finance_operator_action(user_id,permission_id,operation,outcome) values(auth.uid(),p_id,p_action,result);
 return result;
end $$;
create function public.hq_finance_release_workspace() returns jsonb language sql stable security invoker set search_path='' as $$
 select hq_warehouse.finance_release_workspace()
$$;
create function public.hq_act_on_finance_release(p_id uuid,p_action text) returns text language sql security invoker set search_path='' as $$
 select hq_warehouse.act_on_finance_release(p_id,p_action)
$$;
alter table hq_warehouse.finance_operator enable row level security;
alter table hq_warehouse.finance_release_scope enable row level security;
alter table hq_warehouse.finance_operator_action enable row level security;
revoke all on table hq_warehouse.finance_operator,hq_warehouse.finance_release_scope,hq_warehouse.finance_operator_action from public,anon,authenticated,service_role;
revoke all on function hq_warehouse.finance_operator_datasets(),hq_warehouse.finance_release_workspace(),hq_warehouse.act_on_finance_release(uuid,text),
 public.hq_finance_operator_access(),public.hq_finance_release_workspace(),public.hq_act_on_finance_release(uuid,text)
 from public,anon,authenticated,service_role;
grant execute on function hq_warehouse.finance_operator_datasets(),hq_warehouse.finance_release_workspace(),hq_warehouse.act_on_finance_release(uuid,text),
 public.hq_finance_operator_access(),public.hq_finance_release_workspace(),public.hq_act_on_finance_release(uuid,text) to authenticated;
