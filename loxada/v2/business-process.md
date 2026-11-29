# Loxada V2.0 · Business process

Working draft for review. Three departments run their own suppliers, customers, transactions, and support. Super Admin handles company reporting and decisions referred to HQ. A department admin owns the steps below and can assign work to the people who handle payments, fulfillment, or support. [V2.0 draft](v2.md)

## 0. Account lifecycle

Customers register in their own department and can proceed after email verification. Suppliers register or accept an invitation, then go through a department review. Staff receive an authorized assignment. Each title, license, quote, delivery, and purchase still follows its own decision. [Full registration and approval flow](accounts.md)

## 1. Manga & Light Novel

The department earns from sales of digital volumes and printed books.

1. **Onboard the supplier.** Follow the account flow for an author or publisher. Once approved, the supplier can submit the edition for review. The reader sees the credited author and publisher where applicable.
2. **Prepare the offer.** The supplier submits the title, credits, volume, and editions. For digital, they provide the reading files and any preview. For print, they give the format and confirm who supplies and ships copies. The admin records who may authorize each edition, where and when it may sell, and the selling and supplier payment terms. The listings show the available formats, prices, and what each purchase includes.
3. **Sell a volume.** A reader chooses digital or print and sees the total before paying. Digital opens in their library after payment is confirmed. Print follows the physical-order process below. The buyer sees the purchase status and receipt. A purchase keeps the edition and price agreed at checkout.
4. **Make changes and resolve problems.** A supplier reports a bad file, stock change, or rights issue to the admin. The admin can pause the affected edition, correct a file, or stop further sales. Keep past purchases visible to support. If a change affects a paid reader’s access or a print order, the admin resolves that purchase and tells the buyer the outcome.
5. **Settle the sale.** Match payments and refunds to sales and apply each supplier’s terms. The supplier receives a statement and any amount due. When print copies are bought upfront from the supplier, account for their cost separately from sales-based payments.

## 2. Anime

The starting offer is the V1.0 prepaid subscription of ₱200 for 30 days.

1. **Choose the source.** A licensor offers an existing show and supplies the rights and approved video. A producer offers to make a show. For a commission, the Anime admin agrees on scope, cost, delivery milestones, acceptance, and the rights Loxada needs before making a commitment. Refer the proposal to HQ when its approval is required.
2. **Release the episode.** The admin checks that the episode is ready and that the rights cover the release dates and countries. Subscribers see the available episodes. A producer receives the result of each delivery check and can correct a rejected delivery. Payments for production follow accepted milestones and the agreement.
3. **Activate and serve the subscription.** The subscriber sees the price, duration, and availability, then pays. Record one confirmed 30-day period and show its start and end. For every play, check that both the subscriber’s access and the episode’s rights are current.
4. **Handle expiry, withdrawal, and refunds.** Stop playback when the subscription expires or the episode’s rights end. Give the subscriber the reason and what they can do next. A refund or reversed payment updates the paid period under the agreed terms. A second payment while a plan is active follows the renewal decision below.
5. **Close the period.** Reconcile prepaid payments and refunds. Pay licensors or producers under their agreements. Report active subscriptions and viewing from recorded activity. Keep subscription income separate from title viewing.

## 3. Merchandise and physical Manga orders

Merchandise earns from product sales after accounting for the goods and selling costs. Manga owns sales of its printed books. Each department manages its own orders.

1. **Source goods.** A wholesaler quotes finished items, quantities, costs, and delivery. A manufacturer agrees on specifications, sample, quantity, cost, and delivery before making a batch. The department agrees to the order and obtains HQ approval when required. For printed books, the Manga admin uses the print supplier and fulfillment terms for that edition.
2. **Receive and list.** The receiving party counts what arrived and checks condition against the order or approved sample. Record accepted units and hold damaged or rejected units out of sale. Publish the product or book edition, price, and availability. If the supplier ships directly, the selling department needs a quantity the supplier will honor.
3. **Take the order.** The buyer chooses item, quantity, and delivery address and sees delivery fees and the total. Hold the units for the order while payment is pending. On payment confirmation, commit the units and issue a receipt. Release an expired unpaid hold. If payment arrives afterward and stock cannot be committed, resolve the payment and tell the buyer.
4. **Deliver and resolve exceptions.** The warehouse or supplier ships, records tracking or dispatch, and reports delivery or failure. The buyer can check order status. The department handles cancellation, missing parcels, and returns. A returned unit goes back on sale after it is received and accepted. Record the refund and the stock decision separately.
5. **Reconcile.** Match the order, payment, shipment, return, and accepted cost. Pay suppliers according to the accepted delivery or contract milestones. The department can explain units sold, refunds, stock on hand, and the cost of the goods sold.

## 4. Super Admin

1. **Review department results.** Each admin sends approved totals for a defined period after reconciling them with local records. Super Admin can review sales, subscriptions, activity, or stock at the detail the department approved. Customer identities, addresses, and payment details stay with the department.
2. **Correct the record when needed.** If evidence is missing, show figures as unavailable. Return a mismatched batch to the department with a reason. A corrected version replaces the earlier version for that period. Compare figures using their own meanings. For example, stock is a closing balance and receipts are activity over time.
3. **Decide on a proposal.** Manga can propose that Anime explore an adaptation, and Anime can propose that Merchandise explore a product. The sending admin gives the title, reason, and supporting figures. HQ approves investigation, declines, or asks for more. The receiving admin acknowledges the decision and reports feasibility, rights, and cost. A later commitment needs its own decision under the agreed approval rules.

## Rules that apply to every sale

A payment is counted once, against the original purchase and amount. The customer has a clear outcome if payment is pending, fails, or is confirmed after an offer expires. The admin can trace an exception back to the purchase and explain what happened to the customer’s money, access, or goods. For a partial shipment, return, or refund, record the affected order line and quantity. If the supplier was already paid, record any adjustment due under the agreement in the next settlement. Keep the original receipt and payout traceable. The department handles these records even when it shares a summary with HQ.

## Decisions still open

- **Manga.** How long digital access lasts and what the reader receives if a title is withdrawn after purchase. Who sets prices, what suppliers earn, and who commits stock and ships print editions.
- **Anime.** Whether an early renewal adds time after the current plan or waits for expiry. What refunds or credits apply after partial use.
- **Physical orders.** How long holds last, what qualifies for return, and which party pays for return shipping.
- **HQ.** Which commitments need approval and exactly which new V2 figures each department may share.

[Walkthrough tests and revisions](simulation.md)
