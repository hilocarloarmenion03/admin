-- Operator-only read-only checkpoint. Run in the corresponding database, not an app RPC.
-- Nonzero indicates observed records, not completed acceptance; zero is missing evidence.
-- No credentials, personal identifiers or data mutation.
select 'staff records' as checkpoint, (select count(*) from public.staff_roles) as observed_rows
union all
select 'supplier applications' as checkpoint, (select count(*) from public.supplier_applications) as observed_rows
union all
select 'commercial delegations' as checkpoint, (select count(*) from commercial_work.delegation) as observed_rows
union all
select 'executed contracts' as checkpoint, (select count(*) from commercial_work.contract) as observed_rows
union all
select 'accepted delivery linked to contract' as checkpoint, (select count(*) from commercial_work.acceptance a join commercial_work.delivery d on d.id=a.delivery_id join commercial_work.contract c on c.request_id=d.request_id where a.accepted_units>0) as observed_rows
union all
select 'supplier payment linked to acceptance and execution' as checkpoint, (select count(*) from commercial_work.payment p join commercial_work.acceptance a on a.delivery_id=p.delivery_id join commercial_work.payment_execution e on e.delivery_id=p.delivery_id where p.amount=a.payable and p.amount=e.amount and p.provider_ref=e.provider_ref and p.actor<>e.executed_by) as observed_rows
union all
select 'offer terms' as checkpoint, (select count(*) from merch_orders.offer_terms) as observed_rows
union all
select 'costed lots' as checkpoint, (select count(*) from merch_orders.lot_cost) as observed_rows
union all
select 'shipping rates' as checkpoint, (select count(*) from merch_orders.shipping_rates) as observed_rows
union all
select 'orders' as checkpoint, (select count(*) from merch_orders.orders) as observed_rows
union all
select 'paid orders with matching original payment' as checkpoint, (select count(*) from merch_orders.orders o where o.paid_at is not null and exists(select 1 from merch_orders.payment_events p where p.order_id=o.id and p.amount=o.amount and p.currency='PHP' and p.provider=o.provider and p.payment_ref=o.payment_ref)) as observed_rows
union all
select 'delivered lines linked to original order and buyer' as checkpoint, (select count(*) from merch_orders.delivered_lines d join merch_orders.order_lines l on l.id=d.line_id and l.order_id=d.order_id join merch_orders.orders o on o.id=l.order_id and o.buyer=d.buyer_id where d.units>0) as observed_rows
union all
select 'delivered lines with matched cost recorded' as checkpoint, (select count(*) from merch_orders.delivered_lines d join merch_orders.order_lines l on l.id=d.line_id and l.order_id=d.order_id where d.cogs_centavos is not null) as observed_rows;
