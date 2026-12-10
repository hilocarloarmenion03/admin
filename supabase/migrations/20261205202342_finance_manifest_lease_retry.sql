CREATE OR REPLACE FUNCTION hq_warehouse.act_on_finance_release(p_id uuid, p_action text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
       values(s.permission_id,s.dataset,s.period,s.revision) on conflict(permission_id) do update set state='queued',next_attempt=now(),request_id=null,requested_at=null,outcome='lease_reconfirmed'
       where hq_warehouse.transfer_queue.state='held' and hq_warehouse.transfer_queue.outcome='permission_inactive'
       and hq_warehouse.transfer_queue.dataset=excluded.dataset and hq_warehouse.transfer_queue.period=excluded.period and hq_warehouse.transfer_queue.revision=excluded.revision
       and exists(select 1 from hq_warehouse.finance_manifest_binding b where b.permission_id=excluded.permission_id);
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
end $function$
;

CREATE OR REPLACE FUNCTION hq_warehouse.finance_release_workspace()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
 if not exists(select from hq_warehouse.finance_operator_datasets())
 then raise exception 'Finance publication delegation required' using errcode='42501'; end if;
 return (
   select coalesce(jsonb_agg(jsonb_build_object('id',s.permission_id,'dataset',s.dataset,'period',s.period,'revision',s.revision,
     'state',case when held.active then 'held' when b.published_at is not null then 'published'
       when b.permission_id is not null then 'staged' when q.state='staged' then 'held'
       when q.state='held' and q.outcome='permission_inactive' and exists(select 1 from hq_warehouse.finance_manifest_binding mb where mb.permission_id=s.permission_id) then 'ready'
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
end $function$
;

