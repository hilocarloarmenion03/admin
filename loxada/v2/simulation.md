# Loxada V2.0 · Business walkthrough tests

These are tabletop tests of the V2 business rules. Each case follows the parties, money, and delivery until the buyer, supplier, admin, and HQ have a clear outcome. Example transactions are hypothetical. [Business process](business-process.md) · [Accounts and approvals](accounts.md)

## Account walkthrough · Start before the first sale

| Case | What the earlier draft missed | Revised outcome |
| --- | --- | --- |
| A reader, subscriber, and buyer each register for the first time. | It assumed the customer already had an account. | Confirm their email and open the account in that department. A subscriber can return to browse and buy a plan. A buyer gives their delivery address when they order. |
| A supplier invitation expires or reaches the wrong person. | It did not say who can recover the invitation or correct the recipient. | The intended person verifies the invited email. The admin can confirm or correct the destination and reissue the invitation. |
| An existing reader is invited to supply a title. | Opening a second account can separate the person from their purchases. | Check the existing identity and keep the library intact. The existing account can gain the supplier role after review. |
| A supplier’s account is suspended while a paid print order is in transit. | Blocking access alone leaves the buyer without an owner for the order. | The admin records the suspension and assigns the active order for follow-up. Check the buyer's delivery and any supplier settlement separately. |
| A buyer loses access to their email, or a staff member leaves. | The process had no ownership check for recovery or owner for outstanding staff work. | Support confirms ownership before a buyer’s email changes. The authorized admin removes staff access and makes sure outstanding work has an owner. |

### Retest the decisions and handoffs

| Start with | Walk through | Result |
| --- | --- | --- |
| A reader registers with an unconfirmed email. | Try to buy. Confirm the email. Retry the purchase and receive one confirmed payment. | Public preview is available. After email confirmation the reader can buy without staff review. Payment opens only the purchased edition. |
| Both an author and an invited publisher submit a book. The publisher shows authority for digital only. | Verify both supplier accounts, then review requested rights for each format. | Verified suppliers can submit. The publisher can sell the accepted digital edition. The print offer stays unavailable until its rights and fulfillment are ready. |
| An approved licensor provides a video and an approved producer submits a milestone. | Check the streaming countries and dates for the first. Check milestone acceptance for the second. | The episode appears only within its rights. A commission payment follows the accepted milestone and its agreement. |
| A wholesaler delivers five units, one damaged. An invited manufacturer sends a sample. | Count accepted units for retail. Decide whether the sample meets the brief. | Four wholesale units are sellable. The sample review gives the manufacturer a decision on the proposed product and produces no retail stock. |
| A verified Anime subscriber signs in before paying. | Try to play, then confirm payment and try again during the rights window. | Browsing is available. Playback begins only during both the paid period and the episode rights window. |
| A department admin signs in and tries to view another department's supplier records. An HQ technical admin opens an executive report. | Check the work each account was assigned. | Each account stays within its scope. An authorized HQ executive can see approved figures for their report. Supplier contact details and customer identities stay in the department. |
| The email on a supplier invitation already belongs to a customer. | Verify the account owner and trace the existing purchase. | The existing purchase remains accessible under the customer role. The account gets supplier access after an approved application and keeps its library. |

These cases exposed three separate decisions in the flow. Email verification opens the account. Supplier approval opens supplier work. Acceptance of the specific offer and a valid payment determine what can be delivered to the customer.

## Pass 1 · Follow the expected transactions

| Case | What the earlier draft left missing | Revision added |
| --- | --- | --- |
| An author lists one digital volume. A reader pays and reads it. | A receipt alone leaves unclear which edition the reader can open and how the supplier gets paid. | Connect the verified payment to the exact edition in the reader’s library and to the supplier’s settlement terms. |
| A publisher adds print to the same volume. A buyer orders a copy. | Listing the book says nothing about who commits stock, ships it, or reports delivery. | Require a named fulfillment party and confirmed availability before taking orders. Show the buyer dispatch and delivery status. |
| A licensor supplies an episode. A subscriber buys a 30-day plan. | Paying for a plan and having permission to stream a particular episode are separate checks. | Record the paid period and check the episode’s rights at playback. |
| A producer delivers work for a new show. | Delivery alone could trigger payment or release before acceptance. | Record the milestone, acceptance or rejection, and payment due under the agreement. |
| A wholesaler supplies goods. A manufacturer supplies a new design. | Ordered quantities could be mistaken for sellable stock. Manufacturing also needs an agreed sample. | Track sample approval for manufacturing and count only accepted units as sellable stock for both suppliers. |
| HQ reviews three summaries and receives a Manga adaptation proposal. | The aggregate result does not tell the receiving team who acts or whether they can spend. | Record HQ’s decision, the receiving admin’s acknowledgment, and any later commitment decision separately. |

## Pass 2 · Break the revised flows and follow the result

**Covered** means the draft gives the parties a next action and a record of the result.

| Test | Expected business outcome | Result |
| --- | --- | --- |
| Payment confirmation arrives twice for one Manga purchase or Anime subscription. | One recorded payment and one grant of access. The customer can reopen the receipt. | Covered |
| A Manga volume leaves sale after a reader paid. | Block new purchases. Existing buyers keep access under the agreed rights. Give a full refund if access must end and cannot be restored. | Covered |
| A print supplier changes availability, or two buyers try to buy the last copy. | Honor only stock that can be reserved. If payment arrives after an expired hold and stock is gone, give a full refund and contact the buyer. The hold lasts 15 minutes. | Covered |
| A damaged printed book or merchandise item is returned. | Record the return and refund decision. Check the item before changing sellable stock. Connect the order, refund, and stock movement for reconciliation. | Covered |
| An Anime plan is active when a show’s license expires. | The show becomes unavailable. The subscription still covers eligible shows until its own end date. | Covered |
| A subscriber pays again before the current plan expires. | Show the new period before charging. Queue one purchased period to begin at the previous period’s expiry. | Covered |
| A producer misses a milestone, or a manufacturer ships units that fail inspection. | Mark the delivery rejected or partly accepted. Keep rejected work out of release or sale. Reconcile what is owed against the agreement. | Covered |
| A corrected report changes a published total. | HQ can see the corrected period and reconcile it to the department. The correction replaces the previous figures. | Covered |
| Anime receives authority to investigate a Manga adaptation, or Merch receives the same for an Anime product. | The receiver acknowledges the case and checks feasibility. Further commitments go through the required approval. | Covered |

## Pass 3 · Reconcile part of a transaction

A buyer pays for two identical items at ₱100 each, excluding fees. Both arrive. The buyer returns one and the admin approves a ₱100 refund. The returned unit fails inspection.

| Check | Result after revision |
| --- | --- |
| What does the buyer see? | The original ₱200 receipt and a ₱100 refund for one unit. The other unit remains delivered. |
| What does the warehouse see? | Two units went out and one came back. The returned unit is held out of sale. It adds zero sellable units. |
| What can the admin explain? | ₱200 received minus ₱100 refunded leaves ₱100 net cash before fees. Any supplier correction follows the agreement and appears as a separate adjustment if already paid. |
| What can HQ see? | An approved summary with two units delivered and one returned. The department can explain both counts through the order history, including when the refund happened in a later period. |

The earlier flow recorded refunds and stock separately but could still lose which unit the correction belonged to. The process now records the affected order line and quantity. The same check applies to a partial return of a print order. The [business decisions](decisions.md) define the launch rules used in the final pass.

## Pass 4 · Apply the final rules at their boundaries

| Case | Worked outcome |
| --- | --- |
| An existing buyer applies to supply stock using the same departmental email. | Keep the buyer role and its orders. Add supplier access after the admin approves the application. Export no customer or supplier identity to HQ. |
| A ₱100 digital sale has a ₱10 refund and ₱0 tax in this example. The provider charges ₱3. | Split ₱90 into ₱72 for the rights holder and ₱18 for Loxada. Loxada retains ₱15 after the provider fee. If already settled, show the reversal on the next statement. |
| An episode leaves the catalog on day 10 of an active Anime plan. The paid renewal starts at the current expiry. | The subscriber can watch other eligible episodes. The future period stays scheduled. If the customer cancels that unused future period, refund ₱200 once and remove that scheduled period. |
| A payment for the last printed book arrives at the 15-minute expiry, after another order reserves it. | The first hold has expired. A verified late payment creates a refund case and leaves the other order’s stock intact. |
| A routine order costs ₱50,000 under valid delegation. Another contract adds a related ₱0.01. A new Anime commission costs ₱20,000. | The routine order qualifies for local approval only while the other checks pass. Related commitments totaling ₱50,000.01 and the new commission both go to the Owner. |
| Manga sends revised monthly sales with a small protected reader cohort. | The department reconciles against sales and refunds. HQ withholds the protected figure and anything that could reveal it, then publishes the permitted replacement for that period. |
| A reader closes their account with a paid purchase. | Show the effect before confirmation. Keep the minimum purchase evidence needed to resolve the right or a refund. Remove ordinary profile data on the V1.0 timetable. |

These are specification outcomes. The tests describe what the implementation and operating process must demonstrate before launch.


## Pass 5 · Follow a transaction through the close

| Case | Reconciled outcome |
| --- | --- |
| A ₱200 Anime plan provides 10 of 30 days by month-end. The subscriber has already paid ₱200 for a future plan. | Cash received is ₱400. Earned service is ₱66.67 and ₱333.33 remains unearned. The current plan counts as active at month-end. The future plan counts as a start when it begins. |
| A buyer pays ₱200 for two items, cancels one before dispatch, and receives a ₱100 refund. The other item is delivered at an original cost of ₱60. | Cash net of refund is ₱100. Earned sales are ₱100 for the delivered unit. Cost is ₱60 and gross margin is ₱40 before other selling costs. The cancelled unit creates no sale or cost of goods sold. |
| A supplier invoices five items at ₱100 each. The department accepts four and disputes the fifth. A ₱100 advance already applies. The new payout request times out. | Supported payable is ₱400. The remaining amount is ₱300. Hold the disputed ₱100. Confirm the outcome of the original ₱300 instruction before attempting another payment. |
| The first warehouse figures for a day show eight units. A signed correction reports seven. A customer cohort has fewer than ten eligible people. | HQ replaces eight with seven for that day. It does not add the revisions or sum daily balances. Withhold the protected cohort and anything that would reveal it by subtraction. |

The added [close and reporting rules](close-and-report.md) resolve the gaps in these cases. [Launch checks](launch-checks.md) shows which outcomes still need evidence from the running systems.

## Pass 6 · Check the handoff when something changes

| New case | Gap the earlier wording left | Rule now used |
| --- | --- | --- |
| A supplier resubmits their application while the admin is reviewing the old version. | An approval could land on changed information. | Review and approve the exact submitted version. The new version stays under review. |
| A card payment is approved for the wrong amount, then the matching confirmation is sent twice. | A provider's success message could be mistaken for a completed purchase. | The department matches the purchase, amount, and currency. The matching charge alone grants access. Finance returns the mismatched charge through its original route. A repeated notice creates no additional sale or refund. |
| Five paid merchandise units are ordered. Two ship, then one of the three remaining units is recalled. | Calling the whole order shipped or hiding the recalled unit would lose an obligation. | Two units are in transit. Three are still owed from the warehouse. Quarantine the recalled unit and reassign an eligible unit or resolve a remedy for that quantity. |
| A refund is approved on November 30 and the provider confirms the cash on December 2. | One date would misstate either the sales correction or the cash. | Record the credit in November and the confirmed cash refund in December. Both point to the same paid purchase. |
| HQ approves an adaptation investigation, and the department later receives a higher quote. | A feasibility decision could be mistaken for approval to commit money. | The receiving admin acknowledges the investigation decision. An authorized approver decides on the full quote after the required reviews. |

The [operating rules](operating-rules.md) record the decision, owner, and customer or supplier outcome in each case. The [launch checks](launch-checks.md) use the same rules to verify the running apps.

## Pass 7 · Check consistency between teams

| Cross-check | Worked outcome |
| --- | --- |
| Manga quotes ₱100 for a digital volume. One ₱90 charge settles. A separate ₱100 charge settles and its confirmation is sent twice. | Record ₱190 cash received and one sale for ₱100. Return the ₱90 mismatched charge once. The reader gets one library item. The supplier share is based on the valid sale, with taxes and eligible adjustments handled under the agreement. |
| An Anime plan expires at noon on November 30. The customer starts renewal checkout at 11:55 a.m. and payment is confirmed at 12:05 p.m. | Playback stops for the five-minute gap. The new 30-day period begins at 12:05 p.m. and ends at 12:05 p.m. on December 30. The subscriber receives all 30 days, and one start is counted. |
| HQ has published revision 1. Revision 2 passes intake validation but remains unpublished. Then revision 1's release approval is revoked. | Keep revision 1 visible while its approval is valid. After revocation, hide its figures. Revision 2 appears only after a valid publication decision. Keep both versions and their decision history traceable. |
| An approved publisher and author claim the same digital selling rights for a volume. The publisher's print agreement is undisputed. | The rights reviewer holds new digital sales in the disputed scope and reviews existing paid access. The print offer can continue under its own valid terms and stock. Neither supplier's account approval decides ownership. |

These cases align the checkout, access, supplier, and reporting rules with the outcomes shown to each party.

## Pass 8 · Answer the department admin's questions

- **Printed book, November 1–7.** Count a delivery on November 7 at 11:59 p.m. Manila time. Leave a November 8 delivery outside the range, even if it was paid on November 7. Select the printed edition so digital sales stay outside the result.
- **Highest Merchandise buyer.** With ₱1,000 in eligible item sales and ₱300 in approved credits for Buyer A, and ₱800 in eligible item sales for Buyer B, Buyer B ranks first at ₱800. Rank by the same selected period. Keep buyer names and order detail inside Merchandise.
- **Merchandise profit.** Reject November 31 as an invalid date. A valid day with ₱800 in net item sales and ₱500 in reconciled cost shows ₱300 gross profit. If the original cost cannot be verified, show the gross profit as unavailable.

These are business tests using example figures. [Report definitions](close-and-report.md#questions-a-department-admin-can-answer)
