-- Demo only. Must receive exact packet JSON from isolated department sources.
-- Rolls back unless invoked by the isolated-target seed loader.
begin;
do $test$
declare executive_id uuid:=gen_random_uuid(); technical_id uuid:=gen_random_uuid(); packet jsonb; permission uuid; dataset_name text; month_key date; result jsonb; k text:='demo-hq-'||gen_random_uuid()::text;
 packets jsonb:=nullif(current_setting('loxada.demo.packets',true),'')::jsonb;
 expected_month date;
begin
 if packets is null or jsonb_typeof(packets)<>'array' or jsonb_array_length(packets)<>18 then raise exception 'Require 18 exact source-generated demo packets';end if;
 if exists(select 1 from jsonb_array_elements(packets) x where x->>'dataset' not in ('manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly') or x->>'coverage'<>'released' or x->>'revision'<>'1') then raise exception 'Invalid demo packet scope';end if;
 if current_setting('loxada.demo.persist',true)='on' then
  select id into strict executive_id from auth.users where email='demo-hq-executive@example.invalid' and email_confirmed_at is not null and raw_app_meta_data->>'loxada_demo'='true';
  select id into strict technical_id from auth.users where email='demo-hq-technical@example.invalid' and email_confirmed_at is not null and raw_app_meta_data->>'loxada_demo'='true';
 else
  insert into auth.users(id,email,email_confirmed_at,raw_user_meta_data,raw_app_meta_data) values(executive_id,k||'exec@example.invalid',now(),'{}','{}'),(technical_id,k||'tech@example.invalid',now(),'{}','{}');
 end if;
 insert into public.staff_roles(user_id,role) values(executive_id,'executive'),(technical_id,'tech_admin');
 foreach dataset_name in array array['manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly'] loop
  for expected_month in select d::date from generate_series(date_trunc('month',now() at time zone 'Asia/Manila')-interval '6 months',date_trunc('month',now() at time zone 'Asia/Manila')-interval '1 month',interval '1 month') d loop
   if (select count(*) from jsonb_array_elements(packets) x where x->>'dataset'=dataset_name and x->>'month'=expected_month::text)<>1 then raise exception 'Duplicate or missing demo period % %',dataset_name,expected_month;end if;
  end loop;
  insert into hq_warehouse.department_audience(user_id,dataset,purpose_approval,valid_until) values(executive_id,dataset_name,'DEMO ONLY — simulated publication',now()+interval '30 days');
 end loop;
 -- Other approved report types can be opened, but absent data stays absent.
 insert into hq_warehouse.reading_audience(user_id,purpose_approval,valid_until) values(executive_id,'DEMO ONLY',now()+interval '30 days');
 insert into hq_warehouse.department_audience(user_id,dataset,purpose_approval,valid_until) values(executive_id,'anime_title_viewing_monthly','DEMO ONLY',now()+interval '30 days'),(executive_id,'merch_inventory_daily','DEMO ONLY',now()+interval '30 days');
 for packet in select value from jsonb_array_elements(packets) loop
  permission:=gen_random_uuid();dataset_name:=packet->>'dataset';month_key:=(packet->>'month')::date;
  insert into hq_warehouse.export_permission(permission_id,content_digest,steward_evidence,reconciliation_evidence,disclosure_review,valid_from,valid_until) values(permission,encode(sha256(convert_to(packet::text,'UTF8')),'hex'),'DEMO steward — synthetic test evidence','DEMO source reconciliation','DEMO disclosure — isolated data',now()-interval '1 minute',now()+interval '30 days');
  if hq_warehouse.stage_department(permission,packet)<>'accepted' then raise exception 'Exact source packet rejected % %',dataset_name,month_key;end if;
  if hq_warehouse.publish_department(dataset_name,month_key,1)<>'published' then raise exception 'Publication failed % %',dataset_name,month_key;end if;
 end loop;
 perform set_config('request.jwt.claim.sub',executive_id::text,true);
 for packet in select value from jsonb_array_elements(packets) loop
  result:=public.hq_department_report(packet->>'dataset');
  if (select coalesce(jsonb_agg(x-array['period','revision','coverage','through_time'] order by (x-array['period','revision','coverage','through_time'])::text),'[]'::jsonb) from jsonb_array_elements(result) x where x->>'period'=packet->>'month' and x->>'coverage'='released') is distinct from
  (select coalesce(jsonb_agg(x order by x::text),'[]'::jsonb) from jsonb_array_elements(packet->'rows') x) then raise exception 'Exact source/HQ fact mismatch % %',packet->>'dataset',packet->>'month';end if;
 end loop;
 if (select count(*) from public.hq_report_directory())<>6 then raise exception 'Demo executive report directory incomplete';end if;
 perform set_config('request.jwt.claim.sub',technical_id::text,true);
 begin perform public.hq_department_report('anime_subscriptions_monthly');raise exception 'TECH ACCESS FAILED';exception when insufficient_privilege then null;end;
end $test$;
rollback;
