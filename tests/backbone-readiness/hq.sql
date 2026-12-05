-- Operator-only read-only checkpoint. Run in the corresponding database, not an app RPC.
-- Nonzero indicates observed records, not completed acceptance; zero is missing evidence.
-- No credentials, personal identifiers or data mutation.
select 'staff records' as checkpoint, (select count(*) from public.staff_roles) as observed_rows
union all
select 'active Owner mandates' as checkpoint, (select count(*) from hq_owner_finance.mandate where revoked_at is null and now()>=valid_from and now()<valid_until) as observed_rows
union all
select 'published department batches' as checkpoint, (select count(*) from hq_warehouse.department_batch where published_at is not null) as observed_rows
union all
select 'published reading batches' as checkpoint, (select count(*) from hq_warehouse.reading_batch where published_at is not null) as observed_rows
union all
select 'book_sale_fact' as checkpoint, (select count(*) from hq_warehouse.book_sale_fact) as observed_rows
union all
select 'inventory_fact' as checkpoint, (select count(*) from hq_warehouse.inventory_fact) as observed_rows
union all
select 'merch_sale_fact' as checkpoint, (select count(*) from hq_warehouse.merch_sale_fact) as observed_rows
union all
select 'reading_fact' as checkpoint, (select count(*) from hq_warehouse.reading_fact) as observed_rows
union all
select 'subscription_fact' as checkpoint, (select count(*) from hq_warehouse.subscription_fact) as observed_rows
union all
select 'viewing_fact' as checkpoint, (select count(*) from hq_warehouse.viewing_fact) as observed_rows
union all
select 'opportunity proposals' as checkpoint, (select count(*) from hq_opportunities.proposals) as observed_rows
union all
select 'decisions linked to proposal' as checkpoint, (select count(*) from hq_opportunities.decisions d join hq_opportunities.proposals p on p.id=d.proposal_id) as observed_rows
union all
select 'acknowledgments linked to decision' as checkpoint, (select count(*) from hq_opportunities.receipts r join hq_opportunities.decisions d on d.proposal_id=r.proposal_id) as observed_rows
union all
select 'observed current outcome' as checkpoint, (select count(*) from hq_opportunities.delivery_observation o join hq_opportunities.decisions d on d.proposal_id=o.proposal_id where o.result_current and o.result_digest is not null) as observed_rows;
