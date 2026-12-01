# Loxada V2.0 · Launch checks

The business walkthroughs define the expected outcomes. A live launch requires the apps and operating teams to demonstrate the checks below with authorized evidence and actual service arrangements. [Business walkthrough tests](simulation.md)

| System | What is already present | What still needs to work for V2 |
| --- | --- | --- |
| All three departments | Registration, supplier review, and department admin workspaces. | Preserve purchases and approvals when one local account adds a supplier role. Show correct account and offer states. Connect confirmed payment, refund, and settlement to an original transaction. |
| Manga & Light Novel | Supplier title intake, protected chapter delivery, book browsing, a reader library and order history, print dispatch and delivery, and printed sales reports. | Pay for and reopen a specific volume. Sell and deliver the printed edition from accepted stock. Show one refund adjustment in the customer history, supplier statement, and monthly sales figures. |
| Anime | Catalog, playback for eligible paid periods, prepaid plan purchase and renewal, refund requests, subscription reports, and viewing reports. | Confirm a ₱200 purchase and queue a paid renewal through approved checkout. Prove that unused renewal refunds, playback rights, viewing evidence, and earned service reconcile. Accept and pay the correct supplier delivery under its agreement. |
| Merchandise | Shop, bag, address and delivery quote, order history, stock holds, tracked fulfillment, return requests, and sales and stock reports. | Check the quote against approved shipping coverage and real stock. Verify one charge, dispatch, delivery, and a return tied to the original order. Reconcile lot cost and supplier settlement. |
| Super Admin | Governed intake for Manga reading, Anime viewing, and Merchandise inventory. Signed intake and approved executive reports also cover book sales, Anime subscriptions, and Merchandise sales. | Transfer and reconcile the first actual approved financial periods. Verify correction, disclosure, and acknowledgment of referred decisions. |

[Payment and publication readiness](payment-readiness.md) covers gateway setup, binding, and the approved financial transfer.

## Evidence to sign off

| Check | Show these results together |
| --- | --- |
| **Accounts** | Prove a user can sign in after confirmation. Show a supplier invited to a verified customer account, a correction request, and approval of the current application. The customer keeps their purchases, and another supplier cannot see them. Show that a staff departure leaves no unassigned active case. |
| **Manga** | Buy one digital edition and one printed copy of the same volume. Show two offers and the right edition on each receipt. The digital purchase opens in the library once. Print removes one eligible unit at dispatch and earns the sale at accepted delivery. Reconcile the digital share and the print supplier's agreed terms separately. Verify printed-edition sales using an inclusive date range. |
| **Anime** | Buy one plan and one early renewal. Show the periods meet without overlap. Expire one episode's rights while the plan remains active. Then refund the unused renewal. Match access, receipts, and earned service to their own records. |
| **Merchandise** | Receive and inspect a batch, sell the last unit to one buyer, and record the losing buyer's late payment as a refund. For a delivered multi-unit order, return one damaged unit. Show the refund, original cost, and sellable balance. Verify top buyer by net spend and gross profit on a valid date. |
| **HQ** | Submit approved monthly figures and one daily closing stock balance. Reject a batch with unsupported figures. Replay an accepted batch, then publish a correction. Verify each report against department evidence and verify that a small cohort stays protected even through totals. Walk one adaptation or merchandise proposal through acknowledgment and a separate spending decision. |

The department admin checks the business result with the relevant rights or finance reviewer. HQ checks the released summaries and decisions. Record the test case, inputs, expected outcome, actual outcome, evidence references and reviewer. A case is ready when the customer, supplier, department reviewer, and HQ each see what they are authorized to see and the linked figures agree. Record the contracted provider and carrier terms and supplier rights or order agreement before using them for a live transaction.

Repository review for this checklist used [Manga](https://github.com/lozadatech01/mangalightnovel/tree/c99baac), [Anime](https://github.com/hebratech01/anime/tree/d3af55a), [Merchandise](https://github.com/padregandatech01/merch/tree/af90a32), and [HQ](https://github.com/hilocarloarmenion03/admin/tree/fd570c4).
