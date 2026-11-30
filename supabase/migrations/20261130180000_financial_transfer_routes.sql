-- Keep the existing verified department keys. The signature already binds the
-- exact dataset, period, revision, permission, digest and expiry.
alter table hq_warehouse.transfer_route drop constraint transfer_route_project_ref_key;
alter table hq_warehouse.transfer_route drop constraint transfer_route_signing_secret_key;
alter table hq_warehouse.transfer_route drop constraint transfer_route_dataset_check;
alter table hq_warehouse.transfer_route add check (dataset in (
  'manga_title_engagement_monthly','anime_title_viewing_monthly','merch_inventory_daily',
  'manga_book_sales_monthly','anime_subscriptions_monthly','merch_sales_monthly'
));

create unique index department_transfer_projects on hq_warehouse.transfer_route(project_ref)
  where dataset in ('manga_title_engagement_monthly','anime_title_viewing_monthly','merch_inventory_daily');
create unique index department_transfer_secrets on hq_warehouse.transfer_route(signing_secret)
  where dataset in ('manga_title_engagement_monthly','anime_title_viewing_monthly','merch_inventory_daily');

insert into hq_warehouse.transfer_route(dataset,project_ref,public_api_key,verify_key,signing_secret)
select mapping.new_dataset,r.project_ref,r.public_api_key,r.verify_key,r.signing_secret
from (values
 ('manga_title_engagement_monthly','manga_book_sales_monthly'),
 ('anime_title_viewing_monthly','anime_subscriptions_monthly'),
 ('merch_inventory_daily','merch_sales_monthly')
) mapping(existing_dataset,new_dataset)
join hq_warehouse.transfer_route r on r.dataset=mapping.existing_dataset;

create or replace function hq_warehouse.configure_transfer_route(p_dataset text,p_project text,p_public_api_key text)
returns bytea language plpgsql security invoker set search_path='' as $$
declare k pgsodium.crypto_sign_keypair; secret_id uuid; pub bytea; base_dataset text;
begin
 base_dataset:=case p_dataset when 'manga_book_sales_monthly' then 'manga_title_engagement_monthly'
   when 'anime_subscriptions_monthly' then 'anime_title_viewing_monthly'
   when 'merch_sales_monthly' then 'merch_inventory_daily' else p_dataset end;
 perform pg_advisory_xact_lock(hashtextextended(base_dataset,98364));
 if base_dataset<>p_dataset then
   select r.verify_key into pub from hq_warehouse.transfer_route r
   where r.dataset=base_dataset and r.project_ref=p_project and r.public_api_key=p_public_api_key;
   if not found then raise exception 'Verify and configure the base department route first'; end if;
   insert into hq_warehouse.transfer_route(dataset,project_ref,public_api_key,verify_key,signing_secret)
   select p_dataset,project_ref,public_api_key,verify_key,signing_secret
   from hq_warehouse.transfer_route where dataset=base_dataset
   on conflict(dataset) do nothing;
   return pub;
 end if;
 if exists(select from hq_warehouse.transfer_route where project_ref=p_project and dataset<>base_dataset
  and dataset in ('manga_title_engagement_monthly','anime_title_viewing_monthly','merch_inventory_daily'))
 then raise exception 'Project is assigned to a different department'; end if;
 select verify_key into pub from hq_warehouse.transfer_route where dataset=base_dataset;
 if found then
   update hq_warehouse.transfer_route set public_api_key=p_public_api_key
     where dataset=base_dataset and project_ref=p_project;
   if not found then raise exception 'Route target differs'; end if;
   update hq_warehouse.transfer_route alias_row set public_api_key=p_public_api_key
   from hq_warehouse.transfer_route base where base.dataset=base_dataset
     and alias_row.project_ref=base.project_ref and alias_row.signing_secret=base.signing_secret;
   return pub;
 end if;
 k:=pgsodium.crypto_sign_seed_new_keypair(pgsodium.crypto_sign_new_seed());
 secret_id:=vault.create_secret(encode(k.secret,'hex'),'transfer-signing/'||base_dataset);
 insert into hq_warehouse.transfer_route values(base_dataset,p_project,p_public_api_key,k.public,secret_id);
 return k.public;
end $$;
revoke all on function hq_warehouse.configure_transfer_route(text,text,text) from public,anon,authenticated,service_role;
