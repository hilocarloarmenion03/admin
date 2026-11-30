-- V2 supervised monthly finance publications. Audience grants remain dataset-specific.
alter table hq_warehouse.department_batch drop constraint department_batch_dataset_check;
alter table hq_warehouse.department_batch add check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily','manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly'));
alter table hq_warehouse.department_audience drop constraint department_audience_dataset_check;
alter table hq_warehouse.department_audience add check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily','manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly'));
alter table hq_warehouse.department_hold drop constraint department_hold_dataset_check;
alter table hq_warehouse.department_hold add check(dataset in ('anime_title_viewing_monthly','merch_inventory_daily','manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly'));
alter table hq_warehouse.department_hold add check(dataset='merch_inventory_daily' or extract(day from period)=1);
create or replace function hq_warehouse.period_end(d text,p date) returns timestamp language sql immutable strict set search_path='' as $$
 select case when d='merch_inventory_daily' then p+interval '1 day' when d in ('anime_title_viewing_monthly','manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly') then p+interval '1 month' end
$$;

create table hq_warehouse.book_sale_fact (
  dataset text generated always as ('manga_book_sales_monthly') stored,
  period date not null,
  revision integer not null,
  volume_id text not null check (length(trim(volume_id)) between 1 and 160),
  format text not null check (format in ('digital','print')),
  units_delivered bigint not null check(units_delivered>=0),
  earned_sales_centavos bigint not null check(earned_sales_centavos>=0),
  sales_credit_centavos bigint not null check(sales_credit_centavos>=0),
  cash_refund_centavos bigint not null check(cash_refund_centavos>=0),
  primary key(period,revision,volume_id,format),
  foreign key(dataset,period,revision) references hq_warehouse.department_batch on delete cascade
);

create table hq_warehouse.subscription_fact (
  dataset text generated always as ('anime_subscriptions_monthly') stored,
  period date not null,
  revision integer not null,
  offer_id text not null check (length(trim(offer_id)) between 1 and 160),
  paid_period_starts bigint not null check(paid_period_starts>=0),
  month_end_active bigint not null check(month_end_active>=0),
  recognized_plan_revenue_centavos bigint not null,
  primary key(period,revision,offer_id),
  foreign key(dataset,period,revision) references hq_warehouse.department_batch on delete cascade
);

create table hq_warehouse.merch_sale_fact (
  dataset text generated always as ('merch_sales_monthly') stored,
  period date not null,
  revision integer not null,
  sku_id text not null check (length(trim(sku_id)) between 1 and 160),
  sold_units bigint not null check(sold_units>=0),
  returned_units bigint not null check(returned_units>=0),
  recognized_net_sales_centavos bigint not null,
  matched_cogs_centavos bigint,
  gross_margin_centavos bigint,
  check((matched_cogs_centavos is null and gross_margin_centavos is null) or (matched_cogs_centavos is not null and gross_margin_centavos is not null and gross_margin_centavos=recognized_net_sales_centavos-matched_cogs_centavos)),
  primary key(period,revision,sku_id),
  foreign key(dataset,period,revision) references hq_warehouse.department_batch on delete cascade
);

create or replace function hq_warehouse.stage_department(p_permission uuid,packet jsonb)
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
      elsif d='manga_book_sales_monthly' then
        pk:='month'; keys:=array['volume_id','format'];
        metrics:=array['units_delivered','earned_sales_centavos','sales_credit_centavos','cash_refund_centavos'];
      elsif d='anime_subscriptions_monthly' then
        pk:='month'; keys:=array['offer_id'];
        metrics:=array['paid_period_starts','month_end_active','recognized_plan_revenue_centavos'];
      elsif d='merch_sales_monthly' then
        pk:='month'; keys:=array['sku_id'];
        metrics:=array['sold_units','returned_units','recognized_net_sales_centavos','matched_cogs_centavos','gross_margin_centavos'];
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
            not(k in ('inventory_value_centavos','matched_cogs_centavos','gross_margin_centavos') and r->k='null') and
              (jsonb_typeof(r->k)<>'number' or r->>k !~ '^-?[0-9]+$' or abs((r->>k)::numeric)>9007199254740991)))
        then raise exception 'invalid row'; end if;
        insert into hq_warehouse.department_batch(dataset,period,revision,permission_id,content_digest,coverage,through_time)
          values(d,p,rev,p_permission,fingerprint,packet->>'coverage',cutoff);
        if d='anime_title_viewing_monthly' then
          insert into hq_warehouse.viewing_fact(period,revision,title_id,watch_starts,watch_completions,watch_seconds,title_distinct_viewers)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(title_id text,watch_starts bigint,watch_completions bigint,watch_seconds bigint,title_distinct_viewers bigint);
        elsif d='merch_inventory_daily' then
          insert into hq_warehouse.inventory_fact(period,revision,sku_id,warehouse_id,on_hand,reserved,quarantined,available,inventory_value_centavos)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(sku_id text,warehouse_id text,on_hand bigint,reserved bigint,quarantined bigint,available bigint,inventory_value_centavos bigint);
        elsif d='manga_book_sales_monthly' then
          insert into hq_warehouse.book_sale_fact(period,revision,volume_id,format,units_delivered,earned_sales_centavos,sales_credit_centavos,cash_refund_centavos)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(volume_id text,format text,units_delivered bigint,earned_sales_centavos bigint,sales_credit_centavos bigint,cash_refund_centavos bigint);
        elsif d='anime_subscriptions_monthly' then
          insert into hq_warehouse.subscription_fact(period,revision,offer_id,paid_period_starts,month_end_active,recognized_plan_revenue_centavos)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(offer_id text,paid_period_starts bigint,month_end_active bigint,recognized_plan_revenue_centavos bigint);
        elsif d='merch_sales_monthly' then
          insert into hq_warehouse.merch_sale_fact(period,revision,sku_id,sold_units,returned_units,recognized_net_sales_centavos,matched_cogs_centavos,gross_margin_centavos)
            select p,rev,r.* from jsonb_to_recordset(packet->'rows') r(sku_id text,sold_units bigint,returned_units bigint,recognized_net_sales_centavos bigint,matched_cogs_centavos bigint,gross_margin_centavos bigint);
        end if;
        outcome:='accepted';
      end if;
    exception when data_exception or integrity_constraint_violation or raise_exception then outcome:='rejected';
    end;
  end if;
  insert into hq_warehouse.transfer_attempt(operation,outcome,permission_id) values('department validation',outcome,p_permission);
  return outcome;
end $$;

create or replace function hq_warehouse.department_report(dataset_name text) returns jsonb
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
    || coalesce((to_jsonb(f)-array['period','revision','dataset']),(to_jsonb(i)-array['period','revision','dataset']),
    (to_jsonb(bk)-array['period','revision','dataset']),
    (to_jsonb(sb)-array['period','revision','dataset']),
    (to_jsonb(ms)-array['period','revision','dataset']),'{}'::jsonb)
    order by b.period desc,f.title_id,i.sku_id,i.warehouse_id,bk.volume_id,bk.format,sb.offer_id,ms.sku_id),'[]'::jsonb)
  from allowed b left join hq_warehouse.viewing_fact f using(dataset,period,revision)
  left join hq_warehouse.inventory_fact i using(dataset,period,revision)
  left join hq_warehouse.book_sale_fact bk using(dataset,period,revision)
  left join hq_warehouse.subscription_fact sb using(dataset,period,revision)
  left join hq_warehouse.merch_sale_fact ms using(dataset,period,revision));
end $$;

revoke all on table hq_warehouse.book_sale_fact, hq_warehouse.subscription_fact, hq_warehouse.merch_sale_fact from public,anon,authenticated,service_role;
