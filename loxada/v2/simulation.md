# Loxada V2.0 · Business walkthrough tests

These are tabletop tests of the V2 draft. Each case follows the parties, money, and delivery until the buyer, supplier, admin, and HQ have a clear outcome. Example transactions are hypothetical. [Business process](business-process.md)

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

**Covered** means the draft gives the parties a next action and a record of the result. **Decision needed** means the draft identifies who handles the case, but the customer outcome or business rule still needs agreement.

| Test | Expected business outcome | Result |
| --- | --- | --- |
| Payment confirmation arrives twice for one Manga purchase or Anime subscription. | One recorded payment and one grant of access. The customer can reopen the receipt. | Covered |
| A Manga volume leaves sale after a reader paid. | Block new purchases. The admin reviews the existing purchase and tells the reader whether access continues or a refund applies. | Decision needed on digital access and withdrawal |
| A print supplier changes availability, or two buyers try to buy the last copy. | Honor only stock that can be reserved. If payment arrives after an expired hold and stock is gone, handle the payment as an exception and contact the buyer. | Covered. Hold duration is open |
| A damaged printed book or merchandise item is returned. | Record the return and refund decision. Check the item before changing sellable stock. Connect the order, refund, and stock movement for reconciliation. | Covered. Return terms are open |
| An Anime plan is active when a show’s license expires. | The show becomes unavailable. The subscription still covers eligible shows until its own end date. | Covered |
| A subscriber pays again before the current plan expires. | Show the new period before charging. Apply the agreed renewal rule so the buyer can see when the next 30 days start. | Decision needed on early renewal |
| A producer misses a milestone, or a manufacturer ships units that fail inspection. | Mark the delivery rejected or partly accepted. Keep rejected work out of release or sale. Reconcile what is owed against the agreement. | Covered |
| A corrected report changes a published total. | HQ can see the corrected period and reconcile it to the department. The correction replaces the previous figures. | Covered |
| Anime receives authority to investigate a Manga adaptation, or Merch receives the same for an Anime product. | The receiver acknowledges the case and checks feasibility. Further commitments go through the required approval. | Covered. Approval limits are open |

## Pass 3 · Reconcile part of a transaction

A buyer pays for two identical items at ₱100 each, excluding fees. Both arrive. The buyer returns one and the admin approves a ₱100 refund. The returned unit fails inspection.

| Check | Result after revision |
| --- | --- |
| What does the buyer see? | The original ₱200 receipt and a ₱100 refund for one unit. The other unit remains delivered. |
| What does the warehouse see? | Two units went out and one came back. The returned unit is held out of sale. It adds zero sellable units. |
| What can the admin explain? | ₱200 received minus ₱100 refunded leaves ₱100 net cash before fees. Any supplier correction follows the agreement and appears as a separate adjustment if already paid. |
| What can HQ see? | An approved summary with two units delivered and one returned. The department can explain both counts through the order history, including when the refund happened in a later period. |

The earlier flow recorded refunds and stock separately but could still lose which unit the correction belonged to. The process now records the affected order line and quantity. The same check applies to a partial return of a print order. Policy choices listed in the business process remain open.
