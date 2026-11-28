create table hq_warehouse.department_batch (
  dataset text not null check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily')),
  period date not null,
  revision integer not null check(revision>0),
  permission_id uuid not null references hq_warehouse.export_permission,
  content_digest text not null,
  coverage text not null check(coverage in ('released','no_data','withheld')),
  through_time timestamptz not null,
  accepted_at timestamptz not null default statement_timestamp(),
  published_at timestamptz,
  primary key(dataset,period,revision)
);

create table hq_warehouse.viewing_fact (
  dataset text generated always as ('anime_title_viewing_monthly') stored,
  period date not null,
  revision integer not null,
  title_id text not null check(length(trim(title_id)) between 1 and 160),
  watch_starts bigint not null check(watch_starts>=0),
  watch_completions bigint not null check(watch_completions between 0 and watch_starts),
  watch_seconds bigint not null check(watch_seconds>=0 and (watch_starts>0 or watch_seconds=0)),
  title_distinct_viewers bigint not null check(title_distinct_viewers between 0 and watch_starts
    and (title_distinct_viewers>=10 or watch_starts=0)),
  primary key(period,revision,title_id),
  foreign key(dataset,period,revision) references hq_warehouse.department_batch on delete cascade
);
create table hq_warehouse.inventory_fact (
  dataset text generated always as ('merch_inventory_daily') stored,
  period date not null,
  revision integer not null,
  sku_id text not null check(length(trim(sku_id)) between 1 and 160),
  warehouse_id text not null check(length(trim(warehouse_id)) between 1 and 160),
  on_hand bigint not null check(on_hand>=0),
  reserved bigint not null check(reserved>=0),
  quarantined bigint not null check(quarantined>=0),
  available bigint not null check(available>=0 and available=on_hand-reserved-quarantined),
  inventory_value_centavos bigint check(inventory_value_centavos>=0),
  primary key(period,revision,sku_id,warehouse_id),
  foreign key(dataset,period,revision) references hq_warehouse.department_batch on delete cascade
);
create table hq_warehouse.department_audience (
  user_id uuid not null references auth.users(id) on delete cascade,
  dataset text not null check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily')),
  purpose_approval text not null check(length(trim(purpose_approval))>0),
  valid_until timestamptz not null,
  primary key(user_id,dataset)
);

create function hq_warehouse.period_end(d text,p date) returns timestamp
language sql immutable strict set search_path='' as $$
  select case d when 'anime_title_viewing_monthly' then p+interval '1 month'
    when 'merch_inventory_daily' then p+interval '1 day' end
$$;

create function hq_warehouse.stage_department(p_permission uuid,packet jsonb)
returns text language plpgsql set search_path='' as $$
declare
  d text := packet->>'dataset';
  fingerprint text := encode(sha256(convert_to(packet::text,'UTF8')),'hex');
  pk text;
  p date;
  rev integer;
  cutoff timestamptz;
  existing text;
  names text[];
  metrics text[];
  keys text[];
  outcome text := 'rejected';
begin
  if exists(select from hq_warehouse.export_permission where permission_id=p_permission
    and content_digest=fingerprint and revoked_at is null and now()>=valid_from and now()<valid_until)
  then
    begin
      if d='anime_title_viewing_monthly' then
        pk:='month'; keys:=array['title_id'];
        metrics:=array['watch_starts','watch_completions','watch_seconds','title_distinct_viewers'];
      elsif d='merch_inventory_daily' then
        pk:='day'; keys:=array['sku_id','warehouse_id'];
        metrics:=array['on_hand','reserved','quarantined','available','inventory_value_centavos'];
      else raise exception 'unknown dataset';
      end if;
      names:=array['dataset','version',pk,'revision','coverage','through_time','rows'];
      if jsonb_typeof(packet)<>'object' or not (packet ?& names) or packet-names<>'{}'
        or exists(select from jsonb_each(packet) v where v.value='null') or packet->'version'<>'1'
        or jsonb_typeof(packet->'revision')<>'number' or packet->>'revision' !~ '^[1-9][0-9]*$'
        or packet->>pk !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
        or packet->>'through_time' !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?(Z|[+]00:00)$'
        or jsonb_typeof(packet->'rows')<>'array'
        or ((packet->>'coverage'='released') <> (jsonb_array_length(packet->'rows')>0))
      then raise exception 'invalid packet'; end if;
      p:=(packet->>pk)::date; rev:=(packet->>'revision')::integer; cutoff:=(packet->>'through_time')::timestamptz;
      if (pk='month' and extract(day from p)<>1) or cutoff>now()
        or cutoff < (hq_warehouse.period_end(d,p) at time zone 'Asia/Manila')
        or (hq_warehouse.period_end(d,p)+interval '24 months') at time zone 'Asia/Manila' <= now()
      then raise exception 'invalid coverage'; end if;
      perform pg_advisory_xact_lock(hashtext(d),p-date '2000-01-01');
      select content_digest into existing from hq_warehouse.department_batch where dataset=d and period=p and revision=rev;
      if existing is not null then
        outcome:=case when existing=fingerprint then 'accepted' else 'conflict' end;
      else
        names:=keys||metrics;
        if exists(select from jsonb_array_elements(packet->'rows') r where
          jsonb_typeof(r)<>'object' or not (r ?& names) or r-names<>'{}'
          or exists(select from unnest(keys) k where jsonb_typeof(r->k)<>'string')
          or exists(select from unnest(metrics) k where
            not(k='inventory_value_centavos' and r->k='null') and
              (jsonb_typeof(r->k)<>'number' or r->>k !~ '^[0-9]+$' or (r->>k)::numeric>9007199254740991)))
        then raise exception 'invalid row'; end if;
        insert into hq_warehouse.department_batch(dataset,period,revision,permission_id,content_digest,coverage,through_time)
          values(d,p,rev,p_permission,fingerprint,packet->>'coverage',cutoff);
        if pk='month' then
          insert into hq_warehouse.viewing_fact(period,revision,title_id,watch_starts,watch_completions,watch_seconds,title_distinct_viewers)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(title_id text,watch_starts bigint,watch_completions bigint,watch_seconds bigint,title_distinct_viewers bigint);
        else
          insert into hq_warehouse.inventory_fact(period,revision,sku_id,warehouse_id,on_hand,reserved,quarantined,available,inventory_value_centavos)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(sku_id text,warehouse_id text,on_hand bigint,reserved bigint,quarantined bigint,available bigint,inventory_value_centavos bigint);
        end if;
        outcome:='accepted';
      end if;
    exception when data_exception or integrity_constraint_violation or raise_exception then outcome:='rejected';
    end;
  end if;
  insert into hq_warehouse.transfer_attempt(operation,outcome,permission_id) values('department validation',outcome,p_permission);
  return outcome;
end $$;

create function hq_warehouse.publish_department(dataset_name text,period_key date,rev integer)
returns text language plpgsql set search_path='' as $$
declare perm uuid; outcome text:='held';
begin
  perform pg_advisory_xact_lock(hashtext(dataset_name),period_key-date '2000-01-01');
  select b.permission_id into perm from hq_warehouse.department_batch b join hq_warehouse.export_permission p using(permission_id)
    where b.dataset=dataset_name and b.period=period_key and b.revision=rev and b.content_digest=p.content_digest
    and p.revoked_at is null and now()>=p.valid_from and now()<p.valid_until
    and (hq_warehouse.period_end(dataset_name,period_key)+interval '24 months') at time zone 'Asia/Manila'>now()
    for share of p;
  if perm is not null and not exists(select from hq_warehouse.department_batch where dataset=dataset_name and period=period_key and revision>rev and published_at is not null)
  then
    update hq_warehouse.department_batch set published_at=coalesce(published_at,now())
      where dataset=dataset_name and period=period_key and revision=rev;
    outcome:='published';
  end if;
  insert into hq_warehouse.transfer_attempt(operation,outcome,permission_id) values('department publication',outcome,perm);
  return outcome;
end $$;

create table hq_warehouse.department_hold (
  like hq_warehouse.reading_hold including defaults including constraints,
  dataset text not null check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily')),
  primary key(case_id)
);
alter table hq_warehouse.department_hold rename column month to period;
-- A daily inventory hold may cover any calendar day.
alter table hq_warehouse.department_hold drop constraint reading_hold_month_check;
alter table hq_warehouse.department_hold add check(dataset<>'anime_title_viewing_monthly' or extract(day from period)=1);
create index department_active_hold on hq_warehouse.department_hold(dataset,period,revision) where released_at is null;

create function hq_warehouse.department_report(dataset_name text) returns jsonb
language plpgsql stable security definer set search_path='' as $$
begin
  if not exists(select from public.staff_roles s join auth.users u on u.id=s.user_id
    join hq_warehouse.department_audience a on a.user_id=s.user_id and a.dataset=dataset_name and a.valid_until>now()
    where s.user_id=(select auth.uid()) and s.role='executive' and u.email_confirmed_at is not null)
  then raise exception 'Approved executive audience required' using errcode='42501'; end if;
  return (with latest as (
    select distinct on (period) * from hq_warehouse.department_batch b
    where dataset=dataset_name and published_at is not null
    and (hq_warehouse.period_end(dataset_name,period)+interval '24 months') at time zone 'Asia/Manila'>now()
    order by period,revision desc
  ), allowed as (
    select b.* from latest b join hq_warehouse.export_permission p using(permission_id)
    where p.content_digest=b.content_digest and p.revoked_at is null and now()>=p.valid_from and now()<p.valid_until
    and not exists(select from hq_warehouse.department_hold h where h.dataset=b.dataset and h.period=b.period
       and (h.revision is null or h.revision=b.revision) and h.released_at is null)
  )
  select coalesce(jsonb_agg(jsonb_build_object('period',b.period,'revision',b.revision,'through_time',b.through_time,'coverage',b.coverage)
    || coalesce((to_jsonb(f)-array['period','revision','dataset']),(to_jsonb(i)-array['period','revision','dataset']),'{}'::jsonb)
    order by b.period desc,f.title_id,i.sku_id,i.warehouse_id),'[]'::jsonb)
  from allowed b left join hq_warehouse.viewing_fact f using(dataset,period,revision)
  left join hq_warehouse.inventory_fact i using(dataset,period,revision));
end $$;
create function public.hq_department_report(dataset_name text) returns jsonb
language sql stable security invoker set search_path='' as $$ select hq_warehouse.department_report(dataset_name) $$;

create table hq_warehouse.department_disposal_review (
  dataset text not null, period date not null, revision integer not null,
  review_reference text not null check(length(trim(review_reference)) between 1 and 160),
  reviewer text not null check(length(trim(reviewer)) between 1 and 160),
  reviewed_at timestamptz not null default now(),
  primary key(dataset,period,revision),
  foreign key(dataset,period,revision) references hq_warehouse.department_batch on delete cascade
);
create table hq_warehouse.department_disposal_receipt (
  dataset text not null, period date not null, revision integer not null,
  review_reference text not null, disposed_at timestamptz not null default now(),
  primary key(dataset,period,revision)
);
create view hq_warehouse.department_retention_queue as
select b.dataset,b.period,b.revision,r.review_reference,
  exists(select from hq_warehouse.department_hold h where h.dataset=b.dataset and h.period=b.period
    and (h.revision is null or h.revision=b.revision) and h.released_at is null) as held
from hq_warehouse.department_batch b left join hq_warehouse.department_disposal_review r using(dataset,period,revision)
where (hq_warehouse.period_end(b.dataset,b.period)+interval '24 months') at time zone 'Asia/Manila'<=now();
create function hq_warehouse.dispose_department_reports() returns integer
language plpgsql set search_path='' as $$
declare total integer;
begin
  lock table hq_warehouse.department_hold,hq_warehouse.department_disposal_review in share row exclusive mode;
  with eligible as materialized (
    select * from hq_warehouse.department_retention_queue where not held and review_reference is not null
  ), disposed as (
    delete from hq_warehouse.department_batch b using eligible e
    where b.dataset=e.dataset and b.period=e.period and b.revision=e.revision returning b.dataset,b.period,b.revision
  )
  insert into hq_warehouse.department_disposal_receipt(dataset,period,revision,review_reference)
    select d.dataset,d.period,d.revision,e.review_reference from disposed d join eligible e using(dataset,period,revision);
  get diagnostics total=row_count;
  return total;
end $$;

revoke all on all tables in schema hq_warehouse from public,anon,authenticated,service_role;
revoke all on function hq_warehouse.period_end(text,date),hq_warehouse.stage_department(uuid,jsonb),
  hq_warehouse.publish_department(text,date,int),hq_warehouse.department_report(text),
  hq_warehouse.dispose_department_reports(),public.hq_department_report(text) from public,anon,authenticated,service_role;
grant execute on function hq_warehouse.department_report(text),public.hq_department_report(text) to authenticated;
select cron.schedule('hq-reviewed-department-disposal','30 19 * * *','select hq_warehouse.dispose_department_reports()');
