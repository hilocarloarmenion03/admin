-- Audience-scoped publication metadata for the executive report directory.
create function hq_warehouse.report_directory()
returns table(dataset text, latest_period date, coverage text)
language sql stable security definer set search_path='' as $$
  with viewer as (
    select s.user_id from public.staff_roles s join auth.users u on s.user_id=u.id
    where s.user_id=(select auth.uid()) and s.role='executive' and u.email_confirmed_at is not null
  ), audience as (
    select 'manga_title_engagement_monthly'::text dataset
    from viewer v join hq_warehouse.reading_audience a using(user_id) where a.valid_until>now()
    union all
    select a.dataset from viewer v join hq_warehouse.department_audience a using(user_id) where a.valid_until>now()
  ), revisions as (
    select 'manga_title_engagement_monthly'::text dataset,b.month period,b.revision,b.permission_id,b.content_digest,b.coverage
    from hq_warehouse.reading_batch b where b.published_at is not null
      and b.month >= date_trunc('month', now() at time zone 'Asia/Manila')::date - interval '23 months'
    union all
    select b.dataset,b.period,b.revision,b.permission_id,b.content_digest,b.coverage
    from hq_warehouse.department_batch b where b.published_at is not null
      and (hq_warehouse.period_end(b.dataset,b.period)+interval '24 months') at time zone 'Asia/Manila'>now()
  ), latest as (
    select distinct on (r.dataset,r.period) r.* from revisions r join audience a using(dataset)
    order by r.dataset,r.period,r.revision desc
  ), eligible as (
    select l.* from latest l join hq_warehouse.export_permission p using(permission_id)
    where l.coverage in ('released','no_data') and p.content_digest=l.content_digest and p.revoked_at is null
      and now()>=p.valid_from and now()<p.valid_until
      and not exists(select from hq_warehouse.reading_hold h where l.dataset='manga_title_engagement_monthly'
        and h.month=l.period and (h.revision is null or h.revision=l.revision) and h.released_at is null)
      and not exists(select from hq_warehouse.department_hold h where h.dataset=l.dataset and h.period=l.period
        and (h.revision is null or h.revision=l.revision) and h.released_at is null)
  )
  select a.dataset,e.period,e.coverage from audience a left join lateral (
    select x.period,x.coverage from eligible x where x.dataset=a.dataset order by x.period desc limit 1
  ) e on true;
$$;
create function public.hq_report_directory() returns table(dataset text,latest_period date,coverage text)
language sql stable security invoker set search_path='' as $$ select * from hq_warehouse.report_directory() $$;
revoke all on function hq_warehouse.report_directory(),public.hq_report_directory() from public,anon,authenticated,service_role;
grant execute on function hq_warehouse.report_directory(),public.hq_report_directory() to authenticated;
