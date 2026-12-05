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
select 'media' as checkpoint, (select count(*) from anime_playback.media) as observed_rows
union all
select 'rights clearances' as checkpoint, (select count(*) from anime_playback.release_clearances) as observed_rows
union all
select 'purchases' as checkpoint, (select count(*) from anime_billing.purchases) as observed_rows
union all
select 'applied matching PHP 200 charges with owned period' as checkpoint, (select count(*) from anime_billing.charges c join anime_billing.purchases p on p.id=c.purchase_id join customer_catalog.paid_periods t on t.id=p.period_id and t.user_id=p.subscriber where c.applied and c.amount=20000 and c.currency='PHP') as observed_rows
union all
select 'applied Xendit charges with owned period' as checkpoint, (select count(*) from anime_billing.charges c join anime_billing.purchases p on p.id=c.purchase_id join customer_catalog.paid_periods t on t.id=p.period_id and t.user_id=p.subscriber where c.applied and c.provider='xendit' and c.amount=20000 and c.currency='PHP') as observed_rows
union all
select 'applied school-demo charges with owned period' as checkpoint, (select count(*) from anime_billing.charges c join anime_billing.purchases p on p.id=c.purchase_id join customer_catalog.paid_periods t on t.id=p.period_id and t.user_id=p.subscriber where c.applied and c.provider='school_demo' and c.amount=20000 and c.currency='PHP') as observed_rows
union all
select 'attempts linked to authorization and owned paid period' as checkpoint, (select count(*) from anime_playback.attempts a join anime_playback.authorizations z on z.id=a.authorization_id join customer_catalog.paid_periods t on t.id=z.paid_period and t.user_id=z.subscriber) as observed_rows
union all
select 'attempts with independently attested receipt' as checkpoint, (select count(*) from anime_playback.attempts a join anime_playback.verified_attempt_receipt r on r.authorization_id=a.authorization_id) as observed_rows;
