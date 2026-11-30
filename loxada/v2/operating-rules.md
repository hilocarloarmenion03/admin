# Loxada V2.0 · Who does what and what happens next

Use this guide with the four system flows. Each step gives the person responsible, what they need to decide, and what proves the step is finished. [Business process](business-process.md) · [Business decisions](decisions.md)

## Account and supplier decisions

| Starting point | Who acts and what changes | What the person sees |
| --- | --- | --- |
| A customer submits their email and password | The system waits for email confirmation. Confirming the email activates the customer role in that department. A repeat request uses the existing sign-in or recovery flow. | Before confirming, they can browse public offers and resend confirmation. After confirming, they can place orders or pay for a plan. |
| A supplier applies directly or accepts an invitation | The applicant confirms their email, supplies their identity and role details, and submits the application. The department admin reviews the submitted version. Opening an invitation or saving a draft creates no approved role. | The supplier sees **Draft**, **Under review**, **Needs information**, **Approved**, or **Declined**. The admin gives an actionable reason for a request or decline. |
| The applicant changes the submitted details | The supplier submits a corrected version. The admin reviews that version and records the reviewer, date, outcome, and reason. A decision on an earlier version cannot approve the new one. | The supplier sees the current version and what is still needed. Keep their customer purchases usable if they already have a customer role. |
| Staff join, change jobs, or leave | The responsible executive or delegated admin records the work being assigned and its scope. Technical administration applies or removes access against that assignment. Route unfinished cases to another assigned person. | Staff see the workspace for their role. Customers and suppliers can still follow the case through their department after staff changes. |

A department admin reviews the supplier account. Rights and finance reviewers check the specific commercial case independently of its requester. Reuse the person’s verified contact and business name. Ask for representation evidence when they act for someone else. A changed payee or representative requires verification before it can control payouts or future commitments. Keep the existing history attached to the original party.

## From approved supplier to a live offer

| Offer | Required evidence at handoff | Who moves it forward |
| --- | --- | --- |
| **Manga digital** | Title and volume, exact files, public credits, any preview selection, permitted format and market, agreed price, and supplier terms that cover continued access for existing buyers. | The Manga admin records what was accepted and lists that edition. The reader sees the edition, price, and access terms before paying. Fixing a file preserves access for existing buyers when it remains the same edition. A different edition needs its own offer and review. |
| **Manga print** | Exact printed edition, agreed wholesale cost, received quantities, and accepted stock. | Manga sets the retail price and opens the listing after acceptance. Readers see stock and delivery options. Manga owns the order even when a carrier handles delivery. |
| **Anime license** | Episode, approved playable version, license holder, allowed dates and countries, and agreed payment terms. | The Anime admin schedules the episode inside the approved rights window. Withdrawal stops affected playback and opens a case for paid obligations or remedies. |
| **Anime commission** | Brief, supplier offer, full budget, required rights, approval, contract, and milestone acceptance criteria. | The Owner authorizes the commitment after independent checks. The producer delivers against milestones. The Anime admin records what was accepted. Finance checks the invoice and applies any advance before payment. Release still checks the rights and delivered version. |
| **Merch wholesale** | Product and variant, supplier and source, agreed order, actual receipt, accepted quantity, and lot cost. | Warehouse accepts the eligible quantity and keeps rejected goods out of available stock. The Merchandise admin can list the accepted goods with their sale price. |
| **Merch manufacture** | Rights for the specific product, approved project budget and sample-development stage, accepted matching sample, and authority to order the bulk batch. | The Owner decides on the commitment. The Merchandise admin can order bulk after checking the approved sample and scope. Warehouse accepts delivered units against that sample before they go on sale. |

An offer can be **Draft**, **Under review**, **Ready**, **Live**, **Paused**, or **Withdrawn**. “Ready” means the checks for that exact offer passed. When price, rights, files, or specifications change, review the affected terms before publishing the change. A rights expiry stops the affected offer or play at the agreed end time. Keep past purchases and obligations linked to the terms in force at purchase.

## Order, access, and remedy rules

The checkout record needs a customer, the exact offer or item and quantity, the price and fees, and a purchase reference. Shipping also needs a recipient and deliverable address. Use the purchase reference when matching the provider's payment. Give customers a receipt or a clear pending outcome so they can return without paying again.

| Case | Rule and outcome |
| --- | --- |
| Payment matches the original reference, amount, and PHP currency | Record one confirmed payment. Open the digital library item or subscription, or commit the reserved physical units. If the offer can no longer be fulfilled, assign the confirmed amount for refund and tell the customer. |
| Payment is pending, for the wrong amount, or in the wrong currency | The department checks the provider record and resolves the mismatch against the original purchase. No access or shipment is due until a confirmed match is established. If two actual charges settled for one purchase, keep the valid charge and refund the excess once. |
| A customer buys a digital book again | Open their existing library item. If a second charge settled before the match was found, refund the extra charge. Withdrawing the listing stops new sales. Honor existing access or refund the original purchase if it cannot be restored under the rights. |
| A subscriber buys an early renewal | Show both periods before checkout. The queued period starts at the exact end of the active period and lasts 30 days. Permit one queued period. On an approved refund for an unused queued period, remove the scheduled access and keep the refund pending until the provider confirms it. |
| Two buyers try to pay for the last item | Only one order holds the item. The hold is valid before the exact 15-minute boundary. At expiry, release unpaid units. For a verified late charge, check stock again without taking another order's hold. Fulfill if it can be committed or refund the customer. |
| A buyer cancels part of an order or returns an item | Cancel the affected units if they have not been dispatched. After dispatch, use the delivery, return, or loss process. Record the quantity affected and whether it was delivered, returned, replaced, or refunded. A return restores sellable stock only after inspection. Quarantine an owned damaged or recalled unit even when it was allocated. Reassign safe stock to the paid order or agree a remedy. A replacement closes the remedy without a second sale. |
| A customer asks for a refund or sets a dispute in motion | Match the amount to the original payment and any remedies already given. A department admin can authorize a routine refund within the delegated limit after independent finance verification. Route larger or disputed cases to the Owner and finance reviewer. When an external dispute is pending, check the provider before promising a second payment. |

An order can be paid while only part has shipped. Label payment, delivery, and refund separately. “Refund approved” tells the customer a remedy was agreed. “Refunded” is reserved for confirmed money movement. [Close a transaction and report it](close-and-report.md)

## HQ decision and reporting handoffs

- **Report correction.** The source admin submits the dataset, period, version, and reconciliation evidence. The HQ reviewer checks what can be shared and whether the totals are supported. Approval applies to that version. On rejection, return the reason and keep the last approved figures. An accepted higher version replaces them for the same period.
- **Feasibility.** A department admin submits the opportunity, requested decision, applicable rights, and approved evidence. HQ records **Investigate**, **Decline**, or **Return for information**. The receiving admin acknowledges the exact decision and sends back a feasibility result.
- **Commitment.** The requesting admin sends the exact project or purchase, full related cost, scope, budget, and independent reviews. A designated approver decides according to the [authority limits](decisions.md#super-admin-and-financial-authority). A new or increased commitment requires a fresh decision when it exceeds the approved amount or scope. A previously approved obligation can still be settled under surviving terms with current payment authority.

[Launch checks](launch-checks.md) · [Walkthrough tests](simulation.md)
