# Loxada V2.0 · Close a transaction and report it

Use these steps after a customer pays, a department accepts a delivery, or an admin approves a refund. They connect the department's records to what Super Admin can see. Use PHP amounts to the centavo and Asia/Manila reporting dates. [Business process](business-process.md) · [V1.0 finance and reporting rules](https://github.com/hilocarloarmenion03/loxadaentertainmentscompany/blob/main/knowledge/specification/v1.0.md)

## What proves the work is done

| Handoff | Who checks it and what proves completion |
| --- | --- |
| **Checkout to access or fulfillment** | The department matches the provider's confirmation to the original purchase, amount, and currency. A pending, failed, unmatched, or duplicate notice stays in the payment history. Keep an unresolved payment in review. Account for the actual confirmed charge once even if it needs to be refunded. Do not ship or grant access until there is a confirmed match and an eligible offer or stock. A confirmed charge that cannot be fulfilled goes to refund. A second actual charge opens an overcharge case. |
| **Supplier delivery to amount owed** | The department records what it actually accepted. The finance reviewer compares the acceptance, agreement or purchase order, and invoice. Pay only supported quantities or milestones under the agreement. If part is in dispute, hold that part and record what the supplier needs to resolve. An advance already paid reduces the remaining amount due. |
| **Approved refund or supplier payment to settlement** | The authorized payment operator issues the approved amount to the verified recipient. Record whether it is pending, confirmed, failed, or reversed. Check the original transfer before trying again. Count confirmed cash once. A payment instruction or supplier statement alone does not mean money moved. |
| **Dispatch to delivery or return** | The warehouse records what it sent. Carrier evidence or accepted proof confirms delivery for the exact items. A failed shipment stays in a delivery case until resolved. Returns record the received quantity and condition separately from the money refunded. |

If a purchased digital file is unreadable or access fails, support checks the original payment and edition. Restore the purchase if the rights allow. Apply the withdrawal or refund rule if access cannot be restored. A content rights or product safety issue stops new sales or playback for the affected offer. The department assigns someone to resolve existing paid obligations.

## What Finance closes

1. **Match cash.** Match provider receipts, fees, reversals, refunds, and bank transfers to their original purchases or payments. Leave unmatched items on a list with an owner and reason.
2. **Measure what the customer received.** Digital book sales count when paid access is delivered. For Anime, earn the prepaid amount as the service period is provided, with a final rounding adjustment to the centavo. A payment for a future period stays unearned. For physical orders, count sales and the cost of the items at verified delivery. Keep undelivered paid orders and stock in transit separate. If a payment is refunded before the sale is earned, reverse the cash and the amount owed to the customer. Reduce earned sales only when reversing an earned sale.
3. **Match supplier amounts and costs.** Settle digital suppliers on the agreed sale basis and carry any refund correction into the statement. Match wholesale and production payables to accepted supply and applicable milestones. For physical stock, use the oldest eligible accepted lot at the location first. Use that original cost for delivery and its recoverable part for returns. When the original cost is missing, show the affected cost or margin as unavailable.
4. **Review and lock the period.** A finance reviewer checks the totals and unresolved items. Close the verified figures and identify any affected figures that cannot yet be reported. Corrections retain the original and show which period and figure changed.

## What HQ can receive

| Approved report | What a row means and how to read it |
| --- | --- |
| Manga sales | One volume, format, and Manila month. Show digital unlocks or delivered print units, earned sales, and refunds separately. Record approved sales credits in the month they take effect. Record cash refunds in the month the provider confirms them. Link both to the original purchase. Label cash receipts separately from sales. |
| Manga reading and Anime viewing | One work or title and start month, using approved signed-in activity. Count an eligible start once and count completion at the actual end of that release. Calculate the rate from completions divided by starts. A period with zero starts has no completion rate. Distinct readers or viewers across titles or months require a separately supported count. |
| Anime subscriptions | One offer and Manila month. Show paid periods started, active plans at month end, and earned service revenue. An early renewal is cash now and a period start later. Viewing a title does not allocate subscription revenue to that title. |
| Merchandise sales and inventory | Sales are by SKU and delivery or refund month. Show delivered units, inspected returns, net sales, and original costs where verified. The return count and the quantity fit to resell are separate. Stock is a closing balance by product, warehouse, and day. Available units equal owned units at the warehouse minus quarantined units and active unpaid or paid allocations against saleable stock. Dispatched items leave the warehouse balance. Keep the latest valid snapshot for that date. Monthly comparisons use closing dates and do not add daily balances. |

The department checks counts and amounts against source records. HQ checks the period, scope, permissions, and disclosure before authorizing a version. The authorized publisher rechecks that the decision is still valid when releasing it. Use **zero** for verified empty coverage, **unavailable** for missing evidence, and **withheld** for restricted figures. Check small counts and overlapping totals before release. A permitted correction replaces its prior version for the same period, with both revisions traceable. [Business decisions](decisions.md#super-admin-and-financial-authority)

## Questions a department admin can answer

| Question | Filters | What the report shows |
| --- | --- | --- |
| How many printed copies of this book sold in the first week of November? | Manga admin chooses the exact title, volume, printed edition, year, and November 1–7 inclusive in Asia/Manila. | Count units with verified delivery in that range. Show item sales, approved sales credits effective in the range, and net item sales. Paid orders awaiting delivery can be shown separately. Digital copies belong to their own format. |
| Who is the highest-spending Merchandise buyer? | Merchandise admin chooses a start and end date. Rank local buyers by net merchandise spend in that range. | Sum delivered item sales and subtract approved item credits effective in the range, including credits against earlier purchases. Exclude tax and delivery charges. Rank positive totals from highest down and show ties together. Show the buyer name or local reference and the amount. Keep the ranking in Merchandise. |
| What was Merchandise gross profit on a given day? | Merchandise admin chooses one valid Manila date. November ends on the 30th. | Subtract the original cost of delivered goods from net item sales, after supported cost reversals for inspected returns. Include sales credits on their effective date. Show gross profit as unavailable when matching costs are missing. Show operating expenses separately if they are recorded. |

Offer these date ranges in the department reports. HQ can answer only at the detail and time periods a department is approved to share. A monthly release cannot answer a first-week or single-day sales question. The named buyer ranking remains local.
