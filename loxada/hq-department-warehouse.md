# Anime viewing and Merch inventory in Headquarters

HQ accepts the PA06-R2 Anime monthly title viewing and Merch daily inventory datasets through the same independent Steward permission process as Manga. A permission binds the exact SHA-256 digest of PostgreSQL JSONB text, source dataset, version, complete partition, coverage, revision, through-time and rows. Register the independently verified Steward decision, reconciliation and disclosure review with the permission. Operators must check authenticity at intake and confirm revocation status with the source before publication.

| Dataset | Partition and grain | Measures |
| --- | --- | --- |
| anime_title_viewing_monthly | Closed Manila start month, one row per title_id | Watch starts, completions, seconds, distinct viewers. Compute a completion rate from the components. Distinct viewers require the exact title-month grain. |
| merch_inventory_daily | Closed Manila snapshot day, one row per sku_id and warehouse_id | On hand, reserved, quarantined, available and inventory value in centavos. A null valuation means unavailable. Compare snapshots by date and keep quantities and valuation separate. |

Use hq_warehouse.stage_department(permission_id, packet) to validate an immutable candidate. An accepted validation authorizes separate publication review. Call hq_warehouse.publish_department(dataset_name, period_key, revision) only after rechecking the permission. Publish a complete replacement revision for corrections. A no-data or withheld partition carries zero rows. The executive report returns the latest currently authorized publication per period. Withdrawals and holds immediately restrict affected revisions. A failed load leaves prior authorized figures available with their original source through-time.

Purpose-approved audiences are provisioned per executive and dataset in hq_warehouse.department_audience. The public hq_department_report(dataset_name) RPC enforces account, role, confirmation, audience, current permission and retention on read. Source facts remain in their department. The result contains approved work or stock keys, measures and publication metadata. Dataset-specific facts are stored separately at their own grain.

REPORTS_24M runs from the end of the Manila source period. Review department_retention_queue, record case-specific department_hold rows with reason, reviewer and next review date, and enter a department_disposal_review for each expired revision approved for removal. An open hold keeps a revision out of executive reporting and prevents removal. Daily disposal at 03:30 Manila rechecks hold and review, cascades to the facts and records a minimal receipt. Apply the same backup restore and permission reconciliation procedures as the [Manga warehouse](hq-reading-warehouse.md).

## V2 monthly finance releases

All three finance datasets use transport version 1, a complete closed Manila month, the exact-content permission and separate publication described above. The department reconciles the source close and checks customer-cohort disclosure before approving a packet. HQ receives no buyer identity, source payment credential or raw transactions. An independently approved audience is required for each dataset.

| Dataset | Grain | Integer measures |
| --- | --- | --- |
| manga_book_sales_monthly | Volume ID × digital or print format × month | Units delivered, earned item sales, effective approved sales credits, and confirmed cash refunds. Currency measures are PHP centavos. Refunds and sales credits keep separate timelines. |
| anime_subscriptions_monthly | Paid offer × month | Paid periods started, active plans at month end, and earned service revenue in PHP centavos. Early renewals start in their service period. Roll up active plans using the final selected month. V2 counts every paid period start. |
| merch_sales_monthly | SKU × month | Delivered units, inspected return units, recognized net sales, matched goods costs, and gross profit. Amounts are signed PHP centavos. Missing verified costs require both cost and profit to be null. When available, profit equals net sales less matched costs. |

The directory lists an authorized report with its actual latest eligible published period. An empty warehouse has no published figure. Daily and weekly finance questions belong in the department because the approved HQ grain is monthly.
