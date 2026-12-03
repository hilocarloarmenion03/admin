# Metric catalog — current six HQ releases
Authority: dataset definitions in [warehouse](../hq-department-warehouse.md), [close](../v2/close-and-report.md). Do not revive old ad dataset. All source cutoff/coverage/version/access checked. Rates recompute from components; no sum of ratios or distinct accounts. Incomplete/suppressed scope is unavailable, not zero.
| Dataset / grain | Measure | Source and formula / aggregation |
|---|---|---|
| manga_title_engagement_monthly work x month | reading starts/completions | valid deduplicated authorized attempts, verified end; Manila start cohort, sum compatible events |
| same | distinct readers/rate | distinct at released work-month only; completion/start, denominator zero unavailable |
| manga_book_sales_monthly volume x format x month | delivered units; earned sales; credits; cash refunds | digital access/verified print delivery; credits by effective date; cash refunds by confirmed date; net earned=earned-credit, don't deduct cash twice |
| anime_title_viewing_monthly title x month | starts, completion, seconds, distinct | valid playback starts, independently verified endings and unioned eligible intervals; distinct at exact title-month, rate recomputed |
| anime_subscriptions_monthly offer x month | paid_period_starts, active plans, earned service | started eligible paid intervals, excluding cancelled-before-start; final selected month snapshot; allocated earned service centavos, not cash |
| merch_sales_monthly SKU x month | sold/returned units, net sales, matched cost, gross profit | delivered line, inspected return, credit, original lot cost and supported reversal; profit=net sales-matched cost; missing cost blocks profit |
| merch_inventory_daily SKU x warehouse x day | on hand, reserved, quarantine, available, value | closed stock ledger; available=on hand-quarantine-eligible reservations; last selected day, not sum over days; no unknown cost substitution |
HQ decision count = latest accessible case revisions without recorded outcome, not total decisions. Coverage = authorized datasets with published period / authorized datasets; not company-wide completeness. Never sum incomparable unit measures. No company revenue/profit total until accounting definitions and comparable complete scope approved. Future cost/project/settlement data require separate contracts before display.
