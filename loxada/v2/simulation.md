# Loxada V2.0 · Whole-system walkthrough

This is a business simulation for review. Each round starts with a real task, shows what breaks as another party joins, and adds only what is needed to finish the task. The examples are hypothetical. [V2.0 draft](v2.md)

## Round 1 · One supplier and one customer per department

Each department opens with one admin, one supplier, and one customer. An admin can invite a supplier, or the supplier can register. Both routes use the same setup. The department verifies the email and records the supplier type and the name of the responsible person or company. HQ starts with one Super Admin.

| System | First transaction | Records needed to finish it |
| --- | --- | --- |
| **Manga & Light Novel** | An author submits Volume 1. The Manga admin confirms the digital selling terms and lists it. A reader previews a chapter, pays once, and opens the volume from their library. | Title and volume, ordered content, approved edition and price, confirmed payment, and the reader’s access to that volume. The supplier’s terms tell the department what it owes. |
| **Anime** | A licensor grants streaming rights and delivers an episode. The Anime admin checks the rights and release. A subscriber pays ₱200 upfront and can watch eligible episodes for 30 days. | Show and episode, allowed countries and dates, approved video, confirmed payment, and the subscriber’s access start and end. |
| **Merchandise** | A wholesaler supplies a batch. The Merchandise admin checks what arrived. A buyer orders an item, pays, and gets it delivered. | Product and variant, accepted units and costs, price, order and payment, delivery address, and dispatch and delivery status. |
| **Super Admin** | The three departments complete their work. Super Admin needs to know what happened across the company. | One approved summary per department with a reporting period and a clear definition of each figure. Each department keeps its detailed records. |

A payment provider confirms the payment. A carrier or the person shipping records dispatch and delivery for physical orders. A department admin can handle support and payment checks at first. A separate staff role becomes useful when another person needs limited access to do that job.

## Round 2 · More people arrive

| What breaks | Smallest fix |
| --- | --- |
| A second supplier must see only their own submissions and terms. A second customer must see only their own library, subscription, or orders. | Give every person their own account. The system checks both their role and which record belongs to them. Department admin access is limited to that department. Super Admin needs HQ reporting and decision access. |
| A payment confirmation arrives twice, or the customer loses the connection after paying. | Match payment confirmation to the original order or subscription. Record it once. Let the customer reopen the purchase and see pending, paid, or failed. A repeat confirmation cannot grant access or deduct stock twice. |
| A customer requests a refund or reports a missing parcel. | Give the department an order history and a way to resolve the case. Record the refund decision and any resulting access or stock change under the agreed rules. Return stock to sale only after it has been received and checked. |

## Round 3 · Each department adds its next kind of supply

| What happens | What we add and why |
| --- | --- |
| **Manga.** A publisher offers a printed edition of the same volume. Another publisher submits a different title. | Store a separate entry for each edition under its title and volume. Record format, edition-specific price and rights, and the party that ships. If Loxada ships, record accepted stock. If the supplier ships, use confirmed availability and require dispatch updates. Show the reader the format, price, and delivery or digital access terms. |
| **Anime.** A producer offers to make a new show. Later, a licensed episode reaches the end of its rights period. | For commissioned shows, record the agreed budget, deliverables, milestones, and acceptance before scheduling a release or paying for completed work. For all episodes, check the release window and country when the subscriber plays them. Keep subscription expiry separate from episode availability. |
| **Merchandise.** A manufacturer proposes a new collectible. Two buyers try to purchase the last available unit. | Record specifications, approved sample, agreed quantity and cost, and accepted units from the delivered batch. Use the same stock rule for a printed book or a merchandise item. At checkout, reserve the last unit for one order. Convert the reservation when payment clears or release it when the hold ends. |

An author or publisher supplies book content and selling permission. A licensor supplies streaming permission and episodes. A producer supplies commissioned work. A wholesaler supplies finished goods. A manufacturer supplies goods made to the agreed specifications. The department admin accepts supply and handles exceptions. The customer sees the offer and the status of their own purchase.

## Round 4 · HQ starts making cross-department decisions

1. **Each department records events as they happen.** Manga keeps edition sales, refunds, and reading activity. Anime keeps paid periods and verified viewing. Merchandise keeps order, refund, and stock movements. Supplier payments follow the signed or agreed terms and reconcile to the relevant sales, supply, or milestone.
2. **Each admin checks their own reports.** Start with a question they can act on. “Which volume sold most this month?” needs sales by volume, format, and date. “Which show reached the most viewers?” needs defined viewing evidence. “Which products are low on stock?” needs a closing balance by product and warehouse.
3. **Super Admin receives approved summaries.** Load by department and period, check the totals against the source, and use the latest approved correction if a batch is resent. Keep customer names, addresses, and payment details in their department. Show missing periods as unavailable. Report closing stock as a balance at a date. Calculate rates from their underlying counts. Super Admin can filter and drill as far as the approved summary supports.
4. **Strong demand may trigger a proposal.** The Manga admin sends HQ a request to explore an adaptation, with the title and approved figures. HQ records whether Anime should investigate. Anime checks adaptation rights, cost, and a production plan before any commitment. The Anime admin can use the same process to propose merchandise. Merchandise checks product rights, costs, and demand before commissioning stock.

## Round 5 · Customers arrive from farther away

A reader loads a preview slowly, a subscriber sees buffering, or a buyer enters a new delivery address. These are three different problems.

- **Content is slow.** Measure loading or buffering by location. If distance is the cause, deliver images and video through a content delivery network with locations closer to those users. Preserve the access check on paid content. Add a new app or database region when measured delays show those parts need it.
- **A user is outside an approved area.** The department checks where it may sell, stream, or ship before offering the purchase. The user sees a clear availability message.
- **Orders take too long.** Check carrier coverage and delivery performance before adding a shipping service or warehouse. Update fees and delivery estimates before the buyer pays.

## Decisions this simulation leaves open

- **Manga.** Who ships printed books, how long a digital purchase grants access, and how pricing and supplier earnings are agreed.
- **Payments and delivery.** Which services confirm payments, send payouts, and carry parcels, plus the rules for refunds, holds, and late payments.
- **HQ.** Which new V2 figures may be shared and which commitments need a Super Admin decision.

The first walkthrough is complete when a supplier can provide one offer, the department can accept and sell it, the customer receives what they paid for, and the department can reconcile the result and send its approved summary to HQ.
