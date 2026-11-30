# Loxada V2.0 · Experience design

Design for Manga & Light Novel, Anime, Merchandise, and Super Admin. Each screen should let a person tell where they are, what they are looking at, and what they can do next. The examples below are layout sketches. Current and planned capabilities are recorded at the end. [Business specification](v2.md)

## Rules for the four sites

| Element | Use it for | Loxada example |
| --- | --- | --- |
| Main navigation | Destinations with different jobs. Use a compact sidebar for admins and a short top navigation for customers. On mobile, admin navigation collapses behind a labeled **Menu** button. | **Orders**, **Stock**, and **Reports** go to separate workspaces. |
| Tabs | Closely related views of the same item or same dataset. The item name and context stay visible. | **Details**, **Items**, and **History** inside one order when each view has enough content. Use stacked sections for a short record. |
| Links or list rows | Going to another page, record, or report. Give the title itself a link and keep the row keyboard-accessible. | From **Sales**, open a particular printed edition. From an invitation, open the conversation. |
| Panels | A small area with one job. Use inline sections for short information and a side panel for a brief check that benefits from seeing the list beside it. | Preview an order's latest delivery status from the queue. Open the full order to resolve it. Use a full-width detail page on a phone. |
| Form or checkout page | Work that needs input, review, or a confirmed business action. Stay on one page when the steps fit. | **Invite publisher**, **Buy digital**, **Mark as dispatched**, **Approve refund**. Include key amounts and recipients before confirmation. |
| Disclosure | Optional or less frequent controls tucked into a labeled section. | **More filters**, **Compare periods**, **Change table layout**. Keep the active selection visible. |

Use short, specific labels. Label the top-level destination **Reports** and name the reports **Printed book sales**, **Viewing**, or **Gross profit**. Within a report, use **Group by**, **Compare by**, and **Swap rows and columns**. In queues, use business states such as **Awaiting payment**, **Needs information**, or **Refund confirmed**. Use the same name for the same action across the four sites.

Give each page one heading and one clear primary action when it needs one. Put the main content immediately beneath it. A queue with one action can be a table or list. Cards suit actual catalog items and report shortcuts. Keep counters, banners, explanatory paragraphs, and illustrations only where they help a real decision. [NN/G usability heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) · [GOV.UK tabs](https://design-system.service.gov.uk/components/tabs/)

### Sign-in and supplier entry

Put customer registration and sign-in on the customer path. Put **Become a supplier** where suppliers can find it from the public site. Open an invitation on a page that names the department and invited role, then show **Accept invitation** and the current application step. Staff reach their assigned workspace through staff sign-in or an invitation. After sign-in, return the person to the page they requested when they have access. A person with both allowed customer and supplier roles can switch workspace from their account menu.

Ask for the email and password at registration. Ask for book, video, supply, or delivery details at their own step. Required fields have visible labels and a brief reason when the need is unclear. Reuse verified details. After an admin sends an invitation, open that supplier's conversation and show whether the invitation was sent. Put requests for missing information next to the application. [Account process](accounts.md)

## Manga & Light Novel

**Character.** A bookstore and reading room. Warm light surfaces, book covers as the main image, serif headings, and quiet burgundy accents. Supplier and admin pages use the same editorial type hierarchy with practical lists.

| Role | Main navigation | First screen and important steps |
| --- | --- | --- |
| Reader | **Browse**, **Library**, **Orders**. Search is part of Browse. Account and help sit in the account menu. | Browse shows covers and titles. A title lists volumes. Selecting a volume places **Read preview**, **Buy digital**, and **Buy print** together when available. Library opens purchased digital editions. Orders shows print tracking and purchase receipts. |
| Author or publisher | **My titles**, **Messages**, **Statements**. An application in progress appears at the top of their workspace. | Start on My titles. **Add a title** asks for the common book details once. From the title, **Add a volume** shows the digital and print fields for the selected formats. Show what is ready, what needs changes, and what is live. |
| Department admin | **Titles**, **Suppliers**, **Orders**, **Reports**, **Accounts**. Default to the work queue for titles needing review. | Titles shows work needing a decision, then published works. A title detail has **Editions** and **History** if needed. Suppliers opens a list with **Invite publisher** at the top. A supplier record leads with eligibility and contact, with **Application**, **Messages**, and **Titles** as related views. Orders owns print fulfillment and customer remedies. Reports lists Reading and Book sales. |

Book purchase layout. On a phone, the title, cover, and edition choices stack in that order.

```text
Browse books                                     Search   Library   Orders

[Cover]   Book title
          Author · Language

          Volume                       [Select volume]
          Read preview

          Digital edition              [Buy digital]
          Printed edition              [Buy print]
```

Keep the reader focused on the page or chapter. The reader menu shows the current volume and chapter, previous and next chapter, and **Back to library**. If access fails, explain the state and offer **Open receipt** or **Get help**.

## Anime

**Character.** A screening room. Dark slate around video, readable off-white text, and a restrained purple accent for actions. Use approved program art in the catalog. The admin workspace stays lighter and quieter for long review sessions.

| Role | Main navigation | First screen and important steps |
| --- | --- | --- |
| Subscriber | **Watch**, **My plan**. Search lives in Watch. Account and support sit in the account menu. | Watch shows available titles and a **Continue watching** list when there is progress. A title page leads with the next eligible episode and an episode list. My plan shows active dates, any paid renewal, receipts, and **Renew for ₱200** when available. |
| Licensor or producer | **My shows** for licensors or **My projects** for producers, then **Messages** and **Statements**. | A licensor can see the rights window and the video awaiting review. A producer sees the agreed delivery and acceptance steps for each milestone. Both see what the department is waiting for. |
| Department admin | **Catalog**, **Suppliers**, **Subscriptions**, **Reports**, **Accounts**. Default to catalog work needing review. | Catalog puts upcoming releases, rights expiry, and failed delivery checks next to the affected item. Supplier pages manage contacts and proposals. The subscription detail shows paid periods and refunds. Reports lists Viewing and Subscriptions with business labels. |

On an episode page, the player owns the space. Beneath it show episode name, progress, and **Next episode**. If playback is blocked, show the reason near the player and the available action, such as **View my plan**. A rights restriction has its own message so a subscriber knows whether payment would help.

```text
Watch                                              Search   My plan

Show title
[Continue from episode]

Episodes
[Episode name]                                     [Watch]
[Episode name]                                     [Watch]
```

## Merchandise

**Character.** A retail storefront and a practical stockroom. Neutral backgrounds, forest-green actions, and product photography in the catalog. Staff views use plain rows with scannable product, quantity, and status fields.

| Role | Main navigation | First screen and important steps |
| --- | --- | --- |
| Buyer | **Shop**, **Bag**, **Orders**. Product search lives in Shop. Account and support sit in the account menu. | A product page shows pictures, variant, price, and availability beside **Add to bag**. Bag shows what is selected. Checkout shows delivery, item and shipping totals, and **Pay**. Order detail shows amount paid, items, delivery and any refund. |
| Wholesaler or manufacturer | **Supply orders** for wholesalers or **Projects** for manufacturers, then **Messages** and **Statements**. | A wholesale order shows the requested quantity, agreed cost, deliveries, and accepted units. A manufacturing project puts sample review ahead of bulk delivery. Both see the current request and the next action. |
| Department admin | **Orders**, **Stock**, **Products**, **Suppliers**, **Reports**, **Accounts**. Default to orders needing action. | Orders opens a queue such as **To ship**. Use a status filter for related queues. Stock shows receipts, quantities, and closing balances. Products owns listing and price. Reports lists Sales, Gross profit, and Top buyers. |

```text
Orders                                      Search by order or buyer
[To ship ▾] [Date range ▾]

Order                   Delivery status              Next action
Open order              Awaiting dispatch            Mark as dispatched

Inside the order       Items · Delivery · Payment and refunds
```

Pickup and refund actions belong to the specific order line where relevant. Show the 15-minute hold only after a hold exists. On expiry, explain the current stock situation and keep the bag editable. For a pending charge, let the buyer reopen the order instead of creating another payment.

## Super Admin

**Character.** A quiet reporting workspace with a clean light background, dark navy text, and a single blue accent. Use tables with clear units and date ranges. Every figure should show its department and reporting period.

| Role | Main navigation | First screen and important steps |
| --- | --- | --- |
| Executive | **Department reports**, **Decisions**, **HQ accounts** if authorized. | Default to the department report index. Each department entry links to its permitted reports and shows the latest released period. Decisions opens the queue of cases, then the exact request, evidence, decision, and acknowledgment. Spending approval is a separate action on its own case. |
| Technical admin | **Staff access**. Add a technical support destination when there is work to do there. | Open the role assignment list. **Assign access** shows who, what role, and which workspace before confirming. The staff history shows who assigned or removed access and when. |

The department index is a route to each report. Use tabs only for alternative views of the same data, such as **Table** and **Trend**. Keep cross-department reading, viewing, and inventory figures next to their unit and period. Customer and supplier identity details stay within their operating departments. A missing period says **No published report for this period**, and a restricted figure has its own access message.

```text
Department reports                 Published periods

Manga & Light Novel                Reading          Book sales
Anime                              Viewing          Subscriptions
Merchandise                        Sales            Inventory

Navigation
Department reports
Decisions
HQ accounts
```

On a phone, stack departments with their report links. Keep the latest released period beneath each link. Show only reports the current audience can open.

## Reports that update as you work

Open a report with a valid default period and one visible answer. Use the latest supported period, disclose actual coverage, and keep the requested date range visible. A user can change the period even when that period has no data. Keep a report index with named links so people can go straight to the report they already know.

```text
Reports / Book sales

Printed book sales
[Printed edition ▾]  [1–7 November 2026 ▾]      More filters

Copies delivered        Net item sales
[Result]                [Result]

By day                                  Table layout
[Results table]

Delivery dates · Manila time
```

1. **Update in place.** Selecting a date preset, edition, measure, or grouping updates the relevant results without an Apply button. Typing a search waits for a brief pause. A custom range runs when a date selection is committed and both dates are valid. An invalid date stays next to its input with a useful message.
2. **Keep the report steady.** On a new selection, keep the last successful result visible and clearly label it as previous results while a new request is pending. Update summary and table together when the latest request returns. Ignore an older response that arrives afterward. Preserve focus, scroll, and current filters. Remove the old figures immediately if access changes.
3. **Show where you are.** Summarize the scope above the result. Use labeled removable filters and **Reset filters** when there is a change to undo. Put an eligible result link on the row label for drill-down. Show the current hierarchy and a way back. Preserve date and other independent filters when drilling or swapping axes.
4. **Make comparison optional.** Place grouping, pivot, and period comparison under **Table layout** or **Compare periods**. Show a simple result first. Use a chart where trend or comparison benefits from it, and keep the detailed table available. Support one-dimensional filtering, multiple filters together, drill-down, roll-up, and pivot where the published dimensions allow.
5. **Share a view safely.** Keep supported filter, layout, and drill settings in the URL. Update the current URL for filter typing and keep navigation entries for report and drill steps. Refresh restores the current view. Back restores the previous report or drill level. Keep private customer identifiers out of shareable HQ URLs. Recheck authorization when opening a report or detail link.
6. **Separate actions that change the business.** Read-only filtering and sorting update immediately. An action that sends an invitation, pays, publishes, changes rights, or refunds shows what will happen and requires the person to commit that action.

The department can show printed book sales for November 1–7, top Merchandise buyers for a chosen period, and gross profit for a valid date once the required records and reports are implemented. Keep those as named report entry points or searchable report links. A named buyer ranking stays inside Merchandise. [Report questions and definitions](close-and-report.md#questions-a-department-admin-can-answer) · [Metabase dashboard interactions](https://www.metabase.com/docs/latest/dashboards/interactive) · [WCAG On Input](https://www.w3.org/WAI/WCAG22/Understanding/on-input)

## Loading, errors, and smaller screens

| State | What people should see |
| --- | --- |
| First visit to a slow view | The page heading and navigation render first. Use a few skeleton rows in the shape of the report or list, with one accessible loading message. |
| Updating filters | Keep focus on the control. Show **Updating results** in the results area and announce it without interrupting keyboard use. Avoid covering the entire page. After success, show the new scope and result count when helpful. |
| Filter result is empty | State what was searched. Offer **Reset date range** or **Clear search** when that can help. Distinguish verified zero, missing coverage, and withheld values. |
| Error with a previous result | Keep the previous authorized result and its date visible. Say that the update failed and offer **Retry** for the current selection. |
| Form cannot be saved | Keep the fields people entered. Point to the field with a short reason and show an error summary for longer forms. On success, show the record or receipt. During submission, show the pending action and prevent duplicate submissions. |
| Payment or approval is pending | Show status in the order or case. Direct people back to the same record for the next update. Keep its original amount or reviewed version visible. |

At 320 CSS pixels, use one main column. Let report tables scroll within a keyboard-accessible region if necessary. Keep dates, amounts, search, and the primary action visible without scrolling sideways on the page. Place prominent actions within easy reach. Support keyboard navigation, visible focus, readable contrast, reduced motion, and screen-reader status messages. Use comfortable touch targets, ideally 44 CSS pixels for common actions. [WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [WCAG status messages](https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html) · [Carbon loading guidance](https://www.carbondesignsystem.com/building-blocks/core/components/loading/guidelines) · [GOV.UK error summary](https://design-system.service.gov.uk/components/error-summary/)

## Capability check and release evidence

The route review found live supplier invitation and review screens, Manga reading reports, Anime viewing and subscription reports, Merchandise inventory, and the HQ report and decision routes. The three new sales questions still need the V2 transaction data and report paths. Existing account, supplier, and report links should resolve to their new locations when this design is built. Label capabilities under development in release notes and show a report link when it can answer its stated question. [Launch checks](launch-checks.md)

Test the design on phone and desktop, with a keyboard and screen reader, and on a deliberately slowed connection. Use these tasks to judge success.

- A Manga admin starts on their normal work page and finds **Invite publisher** via **Suppliers** without guessing which submenu owns it. A reader can tell digital from print at checkout.
- An Anime subscriber finds the next eligible episode and can tell why one particular episode is unavailable. My plan distinguishes the current paid period from a renewal.
- A Merchandise buyer finds tracking and can see which items are still owed. A store admin finds top buyers and gross profit in Reports and changes the dates without pressing Apply.
- An HQ executive finds the latest approved report by department, opens a referred decision, and can identify its latest status and owner.
- Changing report filters quickly never shows a stale result under a new label. Updating, zero results, unavailable coverage, withheld, and retry each have a distinct state.
- Each screen stays usable at 320, 768, and 1440 CSS pixels. Review contrast, unblocked focus, labels, and order of navigation. Measure speed on representative live pages, using the Core Web Vitals good thresholds as the target. [Core Web Vitals](https://web.dev/articles/vitals)
