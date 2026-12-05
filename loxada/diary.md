# Loxada implementation diary

## 2026-11-18 · Manage Accounts

1. Reviewed the Manga & Light Novel department admin's Account Access screen. The account report appeared before the directory, so staff had to pass the report controls to find and manage an account.
2. Prepared the same directory-first flow for all three department portals. Manage accounts combines name, account type, and access status in one search form. Account analysis opens separately and its linked counts still open the corresponding filtered directory. Existing account actions and permissions are retained.
3. All 29 tests passed in each department repo. Changed files passed ESLint and all three apps built with local placeholder configuration. Browser checks with Manga fixture accounts covered search, filter reset, links to matching accounts, and phone widths of 320 and 390 pixels. Live signed-in verification is pending.
4. Opened draft changes for [Manga & Light Novel](https://github.com/lozadatech01/mangalightnovel/pull/16), [Anime](https://github.com/hebratech01/anime/pull/16), and [Merch](https://github.com/padregandatech01/merch/pull/16).

[Canonical V1.0 business baseline](https://github.com/hilocarloarmenion03/loxadaentertainmentscompany/blob/main/knowledge/specification/v1.0.md)

## 2026-11-18 · OLAP reporting standard

- Adopted slice, dice, drill down, drill up, and pivot as the reporting standard for all Loxada repositories and systems. Authorized drill-through remains available for countable portal records.
- Updated Account Analysis so date filters survive drill-down and drill-up. Department controls keep account group, account types, and access status available together. HQ uses the same date-filter and pivot behavior for staff aggregates.
- Added the [OLAP reporting standard](olap-reporting.md) and linked it from the repository guidance and the company-wide BI design.

## 2026-11-18 · Supplier navigation

- Grouped Invitations & Messages, Applications, and Activity under Suppliers in the Manga & Light Novel, Anime, and Merch admin workspaces.
- Kept the existing routes for conversations, invitations, application reviews, and activity reports. The relevant supplier tab stays selected on detail pages.

## 2026-11-19 · Reporting data and Manga reader design

- Mapped all eight V1.0 reports and 34 measures to their source evidence, grain, reconciliation checks, and eligibility for HQ export. See the [reporting data map](reporting-data-map.md).
- Drafted the [Manga creator-to-reader schema](manga-reader-schema.md) with the existing account and supplier integration, rights and release gates, reading evidence, local mart, and verification cases. The design is ready for review before implementation.

## 2026-11-19 · Manga admin panel grouping

- Moved the live Reader Accounts report into Account Access → Account Analysis. Analytics now groups Title Engagement and Ad Settlements as related business reports. Each reports unavailable while its required source evidence is missing.
- Verified that saved reader account filters retain their scope and moved the changes to the production branch. [Manga PR](https://github.com/lozadatech01/mangalightnovel/pull/18)

## 2026-11-19 · Supplier work panels

- Added a supplier-only work panel in Manga & Light Novel, Anime, and Merch. Each supplier sees the panel name for their role. Grouped Application and Messages under Supplier account.
- Verified six supplier roles at mobile width, including the existing application and conversation links. Logged-out users go to sign-in, customers return to their own portal, and incomplete invitees return to the invitation.
- Merged the navigation and availability screen for [Manga & Light Novel](https://github.com/lozadatech01/mangalightnovel/pull/19), [Anime](https://github.com/hebratech01/anime/pull/17), and [Merch](https://github.com/padregandatech01/merch/pull/17). The [supplier work panel plan](supplier-work-panels.md) records the tabs and the sequence for adding real submission workflows.

## 2026-11-19 · Self-service password recovery

- Added Forgot password to all four sign-in pages. The same recovery flow uses the account’s sign-in email and returns the user to ordinary sign-in after the password changes.
- Kept supplier onboarding and staff privileges separate from account recovery. Documented the hosted Site URL, reset template, and email delivery settings in the [password recovery guide](password-recovery.md).


## 2026-11-19 · Cross-device password recovery

- Made new reset links usable on a different device across all four systems. Supabase still verifies and exchanges each one-time recovery code before the app opens the reset form.

## 2026-11-19 · Manga Title Engagement cube

- Added the Manga reading-attempt fact, a flattened star view over the work, edition, unit and release dimensions, and monthly totals for the V1.0 signed-in reading cohort.
- Added date, content type and verified publisher filters, title breakdown, year → quarter → month drilling and pivoting under Analytics → Title Engagement. Verified cohort completions, distinct-reader totals, coverage rules and role boundaries.
- The dashboard shows Unavailable until the approved supplier submission, editorial release and reader delivery workflows provide reading evidence. Ad Settlements and the multi-fact galaxy depend on a separate reconciled financial source. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/22)

## 2026-11-20 · Manga Title Engagement drill paths

- Open a publisher to see its titles, then a title to see its edition-specific chapters. Open a year or quarter to drill on dates independently while retaining the selected content.
- Verified that release versions of the same chapter roll up together and reads follow the publisher verified for the release. Verified both click paths, roll-up, pivot and exact distinct-reader totals against an isolated database. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/23)

## 2026-11-20 · Manga Title Engagement catalog pickers

- Added direct Publishers, Titles and Chapters selection. Publisher filters narrow the title list, and a title can be selected across all publishers.
- Populated selection controls from approved release dimensions independently of reading coverage. The empty state explains why the title list is disabled before the first release is available. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/24)

## 2026-11-20 · Supplier supply intake

- Added role-specific drafts, immutable submissions and clarification to the Manga, Anime and Merchandise supplier work panels. Department staff can review submitted versions and record or revoke intake qualification against an exact application revision.
- Verified all six supplier roles with separate accounts in isolated databases. Confirmed private drafts, preserved receipts, access isolation and current qualification or invitation gates.
- Documented the handoff from intake to actual rights, delivery and project workflows. Production and manufacturing proposals require an authorized tender source. [Implementation plan](supplier-supply-implementation.md) · [Manga](https://github.com/lozadatech01/mangalightnovel/pull/25) · [Anime](https://github.com/hebratech01/anime/pull/20) · [Merchandise](https://github.com/padregandatech01/merch/pull/20)

## 2026-11-20 · Simpler Manga creator title form

- Split New title into basic title details and a separate Rights for review step. Made supporting references optional and translated the rights fields into plain-language questions.
- Both steps use the same exact-version draft and submission history. Rights review still requires the complete declaration. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/26)

## 2026-11-20 · Structured Manga creator intake

- Replaced free-text language, format, contributor, rights-holder and publication-scope entry with selectable values and individual credit records. A sole creator can record a single declaration tied to the existing application. Kept dates and supporting references optional at intake.
- Verified both submission paths on mobile, field validation, and preservation of historical versions. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/27)

## 2026-11-20 · Manga creator text limits

- Set a 10-character limit on new Manga creator titles and individual contributor and rights-holder name fields. Previously stored longer values can be carried forward. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/28)

## 2026-11-21 · Manga & Light Novel monetization exploration

- Revisited the Manga & Light Novel V1 business model. The three departments remain distinct: Anime uses subscriptions, Merchandise uses purchases, and Manga & Light Novel's monetization is under discussion. Advertising and paid ad removal were considered and explicitly dropped; do not treat them as the current plan.
- Explored chapter unlocks, early access, tips, bundles, pay-per-title and pay-per-volume. The leading proposal is a one-time payment for permanent **digital access per volume**, with **₱5 per volume** as an illustrative affordable price point, not yet a finalized pricing or licensing policy.
- Compared the low-price/high-volume strategy with high-price/low-volume digital publishing. The price of a digital volume is a business decision shaped by creation, translation, licensing, revenue sharing, demand, and platform costs; digital copying costs alone do not determine retail price. Expensive listings may represent collections, so compare like-for-like before drawing conclusions.
- Theoretical example: 20,000 readers buying five ₱5 volumes from one author's title generate **₱500,000 gross sales**. At a 20–30% LOXADA cut, LOXADA's gross share is **₱100,000–₱150,000**, while the creator/rights-holder share is **₱400,000–₱350,000**, before any fees, taxes, or other costs. These are scenario assumptions, not forecasts or observed revenue.
- Product/business direction: **Affordable + Official + Convenient** — legitimate authorized content, very low purchase friction, smooth reading, and easy payments. The aim is to make the official experience appealing compared with unofficial sources; affordability alone does not guarantee adoption.
- LOXADA intends to work with **both independent authors and established publishers**. A single uniform ₱5 price cannot be assumed acceptable to every rights holder; commercial terms, price-setting authority, licensing conditions, payment fees, and sustainability still need agreement.
- **Status:** Discussion recorded only. Pay-per-volume and ₱5 pricing remain proposals pending explicit confirmation; no monetization code, live pricing, payouts, or locked V1 baseline was changed by this diary entry.

## 2026-11-21 · Customer catalogs

- Added customer browsing in Manga, Anime and Merchandise, Anime access status and prepaid offer details, and a browser-local Merchandise bag.
- The catalog entries require approved department records. Protected delivery, payment activation, and order fulfillment remain separate operational milestones. [Customer workflow status](customer-workflows.md)

## 2026-11-26 · Manga OLAP controls

- Added explicit Rows, Columns and Measure selectors, an inclusive Manila month range, a Show grand totals option, and summary totals to Title Engagement. The report uses one content axis and one date axis.
- Preserved linked publisher and title drill-down and date roll-up. Verified cross-year ranges and kept uncovered reading totals unavailable. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/30)

## 2026-11-26 · Manga editorial report layout

- Reorganized Title Engagement around a table setup sidebar and an expandable filter section. The report shows date navigation alongside the results and places selection totals below the table.
- Recorded the shared cube behavior separately from each department’s layout and wording. [Manga implementation](https://github.com/lozadatech01/mangalightnovel/pull/31)

## 2026-11-26 · Warehouse design and executive review

- Documented fact grains, time-dependent dimensions, ETL recovery, privacy and report acceptance across the departments and HQ. Recorded the opening production evidence separately from proposed acceptance tests. [Technical review](warehouse-technical-report.md) · [Executive briefing](warehouse-executive-briefing.md)

## 2026-11-27 · HQ opportunity handoff

- Documented preparation and trusted intake of independently approved Manga-to-Anime and Anime-to-Merch proposals, the executive feasibility decision, and department receipt. Initial HQ verification recorded an empty queue and denied anonymous access. Real case acceptance awaits authorized source evidence. [Opportunity reviews](opportunity-reviews.md)
- The Manga transfer script stages a reconciled month against an exact-digest permission for separate HQ publication. A feasibility case requires its own release authority. [Transfer implementation](https://github.com/hilocarloarmenion03/admin/pull/14)

## 2026-11-27 · Department reporting and production verification

- Manga suppliers can stage chapter assets against a permitted submitted version. Verified publication makes the exact pages available to eligible readers. The reading mart refreshes every six hours for months with recorded source coverage. [Reading model](https://github.com/lozadatech01/mangalightnovel/blob/main/docs/title-engagement.md)
- Anime gained subscription activity reporting, protected playback and title, season and episode viewing analysis. The player records starts. Duration and completion require independently verified playback intervals. [Viewing workflow](https://github.com/hebratech01/anime/blob/main/docs/episode-viewing.md)
- Merchandise buyers gained a persistent bag. The department can ingest accepted lots and stock movements and publish a reconciled SKU and warehouse snapshot when a Manila day closes. [Inventory workflow](https://github.com/padregandatech01/merch/blob/main/docs/inventory-report.md)
- HQ can validate and publish a separately approved Manga month and explore it by work and time. The warehouse received no approved batch during verification. The source databases contained no licensed Anime playback or merchandise stock movements to demonstrate commercial outcomes. [Warehouse guide](hq-reading-warehouse.md) · [Executive briefing slides](warehouse-executive-briefing.pptx)

## 2026-11-28 · Independent department SQL contract verification

- Executed the relevant application migrations in disposable PGlite PostgreSQL databases. Test-only account and transaction rows existed solely in memory. The checks used local stand-ins for Supabase roles, auth and storage metadata, and exercised SQL routines directly. Scheduled dispatch, hosted credentials, provider payment, browser playback and a genuine business transaction require separate verification.
- **Manga and HQ.** Verified supplier page staging, digest validation, exact release publication, reading ETL, late exclusion, withheld cohorts and withdrawn coverage. Passed a Manga-generated closed-month packet across two separate databases. HQ accepted its exact replay and published one fact with all ten isolated starts reconciled. Also verified that an active retention hold preserves an expired partition until review and release, and subsequent disposal produces one receipt. [Manga source](https://github.com/lozadatech01/mangalightnovel/tree/7b84b6d) · [HQ source](https://github.com/hilocarloarmenion03/admin/tree/c2b4c14)
- **Anime.** Verified refusal of unpaid and out-of-territory playback, entitled access, first bytes followed by playing, duplicate start observation, confirmed end, and loss of access after termination. Two overlapping intervals counted as 30 seconds of content, one start, one completion and one viewer at the episode-month grain. Progress and end evidence in this check entered through the trusted SQL interface. [Anime source](https://github.com/hebratech01/anime/tree/db80fbb)
- **Merchandise.** Verified per-buyer cart isolation and stale price, stock and revision guards. Tested a lot receipt, movement and reviewed close producing a reconciled inventory snapshot. Confirmed idempotent retries, rejection of a late movement against a closed period, correction reconciliation and unavailable valuation. Sales, payment and fulfillment require separate source evidence. [Merchandise source](https://github.com/padregandatech01/merch/tree/21e3f48)
- **All three source-to-HQ contracts.** Passed department-generated, closed-period packets through HQ staging, repeated the same transfer, published each revision and queried the executive report. Each dataset denied an executive lacking its audience permission. After authorization the authenticated report matched every source measure. Anime returned ten isolated starts, ten completions, ten viewers and 300 seconds. Merchandise returned twelve on hand, two reserved, one quarantined, nine available and an unknown valuation. These counts belong to the disposable test harness only. [HQ integration](https://github.com/hilocarloarmenion03/admin/pull/22) · [Anime export](https://github.com/hebratech01/anime/tree/788c162) · [Merchandise export](https://github.com/padregandatech01/merch/tree/e59c9d6)

## 2026-11-29 · Question-first analysis

- Rebuilt account analysis across HQ and the departments. Business questions lead the report, and filter and pivot controls are available in context.
- Rebuilt department reports for Manga engagement, Anime viewing and subscriptions, and Merchandise inventory, along with the three HQ cubes. The work uses the existing governed definitions for periods, totals, withheld cohorts and unavailable coverage. [Reporting standard](olap-reporting.md) · [HQ implementation](https://github.com/hilocarloarmenion03/admin/pull/25)
- Added route loading and retry states across the apps. Sign-in, registration where available, and password recovery show a pending action while the request runs.

## 2026-11-29 · V2 whole-system walkthrough

- Added a discussion draft that follows first sales, access checks, new supplier types, HQ reporting, and growth across the four systems. [V2 walkthrough](v2/simulation.md)

## 2026-11-29 · V2 business process and walkthrough tests

- Drafted the business flows for all four systems and walked through normal transactions, exceptions, and partial returns in three passes. Recorded revisions and open decisions. [Business process](v2/business-process.md) · [Walkthrough tests](v2/simulation.md)

## 2026-11-29 · V2 account lifecycle

- Added registration, supplier invitations, staff assignment, recovery, suspension, and closure to the business process. Walked through account problems before and after a sale. [Account process](v2/business-process.md#0-account-lifecycle) · [Account tests](v2/simulation.md#account-walkthrough--start-before-the-first-sale)

## 2026-11-29 · V2 registration to first transaction

- Specified what each role gives, why it is needed, who reviews it, and which business action it unlocks. Walked through separate identity, supplier, offer, payment, and staff decisions. [Accounts and approvals](v2/accounts.md) · [Walkthrough tests](v2/simulation.md)

## 2026-11-30 · Final V2 business choices

- Set the launch rules for account roles, supplier approval, digital and print books, Anime renewal, physical checkout, refunds, supplier payments, and HQ authority. Aligned the V2 documents and added tests for the key money, access, and approval boundaries. [V2 decisions](v2/decisions.md) · [Final walkthrough](v2/simulation.md#pass-4--apply-the-final-rules-at-their-boundaries)

## 2026-11-30 · V2 close and launch review

- Audited the order, delivery, refund, supplier payout, and HQ report handoffs. Added period-close rules and reconciled four worked cases. Recorded which V2 outcomes still need live evidence. [Close and report](v2/close-and-report.md) · [Launch checks](v2/launch-checks.md)

## 2026-11-30 · V2 operating rules and sign-off evidence

- Made the registration, approval, supply, payment, fulfillment, and HQ handoffs explicit. Checked changed applications, mismatched payments, partial fulfillment, credits across months, and authority to spend. [Operating rules](v2/operating-rules.md) · [Launch checks](v2/launch-checks.md)

## 2026-11-30 · V2 handoff consistency review

- Clarified the outcome of mismatched payments, late renewals, disputed edition rights, and revoked HQ releases. Replayed each handoff across the connected business rules. [Consistency walkthrough](v2/simulation.md#pass-7--check-consistency-between-teams)

## 2026-11-30 · V2 department report questions

- Defined how to answer printed-edition sales for a week, top Merchandise buyers by net spend, and Merchandise gross profit for a day. Checked date boundaries, refunds, costs, and access scope. [Report questions](v2/close-and-report.md#questions-a-department-admin-can-answer)

## 2026-11-30 · V2 experience design

- Researched navigation, accessibility, loading, and analysis patterns. Designed role-specific routes and layouts for the four systems, including in-place report filtering and capability checks. [Experience design](v2/ux-design.md)

## 2026-11-30 · First V2 experience rollout

- Manga opens the admin into Titles and puts **Invite publisher** in Suppliers. Authors and publishers can reach their titles, messages, and application. Title Engagement updates when its controls change. [Navigation](https://github.com/lozadatech01/mangalightnovel/commit/4683310) · [Title Engagement](https://github.com/lozadatech01/mangalightnovel/pull/34)
- Anime separates **Watch** from **My plan** and groups staff analytics under Reports. Viewing and subscription filters update in place. My plan uses verified access and paid period history. [Anime rollout](https://github.com/hebratech01/anime/commit/a537fc1)
- Merchandise separates **Shop** from **Bag**. Administrators can reach inventory from Reports, and its stock filters update as they change. Checkout remains unavailable in the bag. [Merchandise rollout](https://github.com/padregandatech01/merch/commit/fab7990)
- HQ opens on **Department reports** and shows the releases the current executive can access. Decisions and Staff access have their own navigation entries. [HQ rollout](https://github.com/hilocarloarmenion03/admin/pull/43)
- Account Analysis on all four sites updates as staff change filters. Production checks covered pending feedback, previous results, preserved keyboard focus, reloading a filtered URL, and fitting smaller and larger screens. [UX implementation target](v2/ux-design.md)

## 2026-12-01 · V2 checkout and finance reports

- Installed PayMongo payment confirmation across the three departments. The confirmation must match the original purchase and trusted provider session. Live checkout remains disabled while merchant and physical shipping setup are pending. Anime's **My plan** now shows the prepaid offer, paid periods, payment history and unused renewal refund requests. [Payment readiness](v2/payment-readiness.md) · [Anime billing](https://github.com/hebratech01/anime/pull/26)
- Added **Printed edition sales** under Manga reports and **Highest-spending buyers** and **Daily gross profit** under Merchandise reports. Verified the printed sales route with November 1–7 selected and confirmed the profit screen rejects November 31. The report distinguishes missing reconciliation from a verified zero. [Manga sales](https://github.com/lozadatech01/mangalightnovel/pull/37) · [Merchandise reports](https://github.com/padregandatech01/merch/pull/26)
- Installed all three monthly finance exports and added separate approved book sales, subscriptions and merchandise sales reports at HQ. The scheduler and audience checks passed in production. The first finance release is pending an actual reconciled month and approval at both ends. [HQ reports](https://github.com/hilocarloarmenion03/admin/pull/46) · [Signed transfer routes](https://github.com/hilocarloarmenion03/admin/pull/47)
- Added Manga book browsing, the reader library and order history, and **Orders → Print orders** for dispatch and delivery. Verified production entry points. Isolated database tests covered delivery-based sales, exact-edition unlocks, and refunds. [Manga orders](https://github.com/lozadatech01/mangalightnovel/pull/39)
- Added Merchandise delivery quotes, stock holds, order history, buyer help requests, and dispatch and delivery for delegated warehouse staff. Verified the buyer checkout and both order views at phone and desktop widths. Isolated database tests covered stock contention, partial delivery, late payments and inspected returns. A real carrier rate and approved stock are required for a live quote. [Merchandise orders](https://github.com/padregandatech01/merch/pull/28)

## 2026-12-01 · OLAP browsing by result

- Reworked the cube entry points into browsable results. Manga uses a contents list, Anime uses grouped episode and period lists, Merchandise uses product and warehouse cards, and HQ uses grouped summaries. Account analysis uses expandable groups with the same authorized record links. A comparison table is available from each browsing view. [Reporting standard](olap-reporting.md)

## 2026-12-01 · HQ account analysis refresh

- Made the role count and composition the starting point for HQ account analysis. Added a date and role switch beside the breakdown, moved live filters into a disclosure, and kept year, quarter and month drill links on the results. Removed the decorative blocks caused by empty update announcements. The same report is available through Staff access and HQ accounts.

## 2026-12-01 · V2 account and catalog alignment

- Removed Manga's legacy Ad Settlements tab. Customer signup in all three departments collects email and password and continues to require email confirmation.
- Opened direct applications for all six supplier types. A customer can start an application from **Supplier workspace** under the same verified login. The original customer account and purchase history remain in place, and approval is required before this additional role can manage supply work. A login supports one supplier relationship at a time. A department admin can also invite an existing customer into that workspace, where the customer accepts or declines using the same verified login. New contacts still receive email invitations.
- Added guest browsing in Anime and Merchandise using published catalog fields. Paid playback, purchases and order history continue to use the signed-in account.

## 2026-12-02 · Public catalog entry and role walkthrough

- Manga, Anime and Merchandise now open on their public catalog. Anime and Merchandise distinguish an empty catalog from a search with no matches.
- Fixed the Manga author Messages route so it explains where the first conversation comes from when the author has yet to apply.
- Walked through all 14 existing QA logins on the four live sites. Five supplier logins reached their invitation screen with no invitation record. Catalog, order and reporting screens showed their actual empty or restricted states. The walkthrough created no production business records.

## 2026-12-02 · Live supplier invitation walkthrough

- Used the staff and customer interfaces to send and accept in-account invitations for the existing Manga reader as a publisher, Anime subscriber as a licensor, and Merchandise buyer as a wholesaler. In each case the admin saw setup complete, the customer reached the supplier application, and the original library, plan or order history remained accessible. These were marked QA invitations. No supplier application was submitted or approved.

## 2026-12-02 · Ecosystem workflow test

- Ran each supplier role through application submission, verification, any required qualification or project brief, supply submission, retry and department review in isolated databases. Verified that the applicant preserved customer access and could not submit before their supplier approval.
- Exercised Manga digital access and print fulfillment, Anime payment confirmation, renewal, viewing and refunds, and Merchandise checkout, delivery, returns and credits. Verified local report reconciliation and passed department-generated aggregate packets through HQ staging, publication, audience access and correction checks in isolation.
- Production had zero submitted applications, supply work items, book editions or other offers, paid purchases, and approved financial releases across the three departments. Six HQ transfer routes were configured, with an empty queue and no published financial rows. The current UI supports collecting supply submissions and viewing released reports. Approved offer publication and finance release still require the controlled operator handoffs documented in the launch procedures.

## 2026-12-02 · Manga digital offer release

- Added **Titles → Digital releases**. A staff member assigned an independently verified rights and finance approval can publish the exact submitted digital volume. Publication registers the paid edition, chapter files and entitlement mapping in one transaction.
- In isolation, verified a wrong manifest is rejected without exposing chapter files or creating a public offer. A valid publication is safe to retry. Confirmed checkout and paid reading were verified against the resulting catalog entry.
- The approval packet and chapter delivery authorization still require trusted operators and verified evidence. The rollout created no production approval or offer. Print, Anime and Merchandise offer publication, and the HQ finance release interface remain separate work. [Manga release procedure](https://github.com/lozadatech01/mangalightnovel/blob/main/docs/volume-checkout.md#release-an-approved-digital-volume)

## 2026-12-02 · Second branch role-focused redesign (HQ and Manga only)

- Reinstated HQ staff and executive workspaces with separate role-scoped navigation, and Manga editorial administration with Publishing, Accounts and Intelligence. Existing pages and authorization preserved; both initial preview builds reached READY. No production promotion or database mutation.
- Reused authorized department and local OLAP reports and added a six-closed-month evidence gate, descriptive monthly values, diagnostic period comparison, trailing-three-month baseline with rolling error, and rule-based advisory review guidance. No generated commercial facts or automatic decisions.
- Manga now has a read-only published-book catalog, restored submissions, release, print fulfillment, invitation and conversation screens. Staff provisioning, print publication, finance settlement, complete digital sales reporting and other operator-only workflows are not claimed complete. Other account workspaces remain in reset state on second. Added evidence-gate unit tests; no live signed-in test recorded here.

## 2026-12-03 · BI engineering skill application (second)

- Standardized evidence gates and rolling baseline comparison. Preserve existing OLAP reports, independent release authority and V2 rules. See [BI engineering](bi-engineering.md). Department branch work is tracked in each repository; no live DB mutation or manual deployment in this change. Build, SQL and signed-in checks are release gates.

## 2026-12-03 · Account creation and production release policy

- User requested generic **Create account** wording across departments and production releases for updates. HQ remains staff-provisioned only. Anime Prime Producer is invitation-only (public signup and subscriber self-application restricted; existing records unchanged). Licensor applications remain public. See V2 decisions. Changes must pass release checks; document any pending deployment or database verification rather than claiming completion.

## 2026-12-03 · UI-COPY-001 — flagged UI anti-pattern

- User explicitly rejected the unnecessary signup paragraph explaining prepaid access and supplier verification/review. **UI-COPY-001** — No internal workflow exposition in user-facing UI. Keep screens task-focused: labels, inputs, actions, actual status and essential guidance. Put business rules and approval procedures in documentation or context-specific help. Preserve required disclosures, material terms, consent and actionable security/error guidance. Review visible copy before release.
- Anime signup removes redundant workflow paragraphs; account choices, validation and backend enforcement remain unchanged.

## 2026-12-03 · Integrated architecture slice 1

- Established [shared architecture contracts](architecture/README.md) and aligned older account documentation with Prime Producer invitation-only policy. Reuse six approved report routes. HQ overview, department reports and case review reorganized against existing authorized sources. Source approval status and HQ publication are independent. No new spending or staff authority, fabricated history or automatic approval. Remaining vertical slices tracked in architecture/implementation-status.md; verify production and signed-in checks separately.

## 2026-12-03 · Integrated architecture slice 2

- Implemented source proposal authoring (Manga and Anime), exact approved source/HQ evidence binding, executive audience checks and case detail, receiving investigations (Anime and Merch), persisted acknowledgment/findings, and trusted operator relay functions. No automatic transfer claimed. Source/HQ release prerequisites remain: HQ had zero published engagement periods and zero cases at inspection. No fabricated production data or spending authority. See opportunity-reviews.md and architecture/implementation-status.md.

## 2026-12-03 · Integrated architecture slice 3A

- Implemented signed source intake, verified HQ receipt/outcome feedback, scheduled bounded retry and fail-closed fresh source observation checks. Existing independent release approval and exact published evidence gates retained. Receiving decision and findings transport remains operator-mediated. No fictional report/case records. See architecture/integration-contracts.md for scope and remaining dependencies.

## 2026-12-03 · Integrated architecture slice 3B

- Added independently reviewed HQ decision delivery, signed receiving department exchange, expiring authorization leases, acknowledgment and reviewed findings synchronization. No automatic approval, funding or fabricated data. See architecture/integration-contracts.md.

## 2026-12-03 · Slice 4
Restored preserved customer and supplier portal routes in all three departments, checked direct supplier qualification at entry, retained Prime Producer invite-only, removed unsupported activity tabs. Added HQ technical-only staff directory and status of actual case synchronization and scheduled task configuration. No staff grants or business commitments changed. Authenticated browser, live payment/entitlement and positive case checks remain outstanding.

## 2026-12-03 · Slice 5A
HQ staff change queue: Executive records exact assignment/handover and Technical Admin applies; restrict onboarding to verified operator-staged identities, reject self-action, stale changes and last-role removal. Preserve access history; no actual staff role changed during testing. Executive/Owner onboarding and department delivery remain separate.

## 2026-12-03 · Slice 5B
Added Manga digital supplier statement preparation, independent release and private supplier history; no payout. Connected delegated disclosure review/withdrawal UI on HQ and all three departments to exact existing approval functions. Authorization tests used temporary rollback-only delegations; no lasting new rights or fictional business data. HQ staff role removal revokes disclosure grants. Remaining contract/budget/Owner and payment workflows require actual authority and source evidence.

## 2026-12-04 · Slice 6
Anime and Merchandise commercial workspaces connect current supplier offers to budget, independent approval, executed contract evidence, delivery, acceptance and externally confirmed payment evidence. Installed new release-clearance and stock-lot gates; existing records preserved. Verified access and negative intake tests. Zero actual budgets, commercial delegations and submitted offers; two confirmed department admins each, insufficient for four distinct pre-contract actors. No financial transaction or actual delegation performed. Central Owner transport and full commercial acceptance remain incomplete. See architecture/commercial-lifecycle.md.

## 2026-12-04 · Slice 6B
Manga digital payout controls now use released statements and cumulative prior confirmed payments. Named distinct actors, exact digest, one unresolved request and unique external payment reference. Supplier-only payment history. Corrected two SQL alias ambiguities and reran rollback-only and unauthorized access checks. No actual payout or delegation. Remaining central Owner, printed-book procurement, contract corrections, actual authority/evidence and full acceptance remain explicit.

## 2026-12-04 · Small-team redesign
Replaced excessive distinct-person constraints with transaction-level segregation. Compatible scoped functions can share an existing account; independent routine approval and separate payment execution/reconciliation remain required. No new account types or permanent grants. Preserved Owner authority and existing limits. Updated department migrations and UIs; documented acceptance gaps.

## 2026-12-04 · Slice 7A
Added HQ department permission queue and signed scoped grant/revoke delivery to existing local authority records. Executive authorization and Technical Admin application remain separate. No Owner grant or new accounts. Department receipt is required to report application; stale staff or prior state rejected. No permanent privileges seeded.

## 2026-12-04 · Slice 7B
Central Owner financial decision workspace for Anime/Merch initial budgets and exceptional commitments. Existing HQ executive identity only with independently verified mandate; no ordinary executive promotion or duplicate department Owner account. Signed exact reviewed packet, local reservation and receipt; no real mandate or budget created. See central-owner-finance.md.

## 2026-12-04 · Slice 7C
Added independently reviewed pre-contract cancellation, reserve release, corrected requests and executed-contract protection in Anime/Merch. Populated rollback-only routine and central Owner tests passed. Added technical route monitoring without financial content, and global same-reference duplicate-budget prevention. No real Owner mandate or money movement.

## 2026-12-04 · Slice 8A
Connected Manga print quotes and two-person procurement to approved stock release, FIFO lot cost and external settlement evidence. Extended existing HQ scopes and financial route to Manga. Initial source migration delimiter error corrected before successful database installation. No permanent test grant or business data. Remaining repeat replenishment, corrections, external payment provider and browser acceptance.

## 2026-12-04 · Slice 8B
Added independently verified full contract completion across Manga, Anime and Merchandise. Fresh wholesale quote revisions can follow completed contracts in Manga and Merch under the same budget; no reuse of spent money, old quote or alternate budget. All three populated rollback-only tests passed; no accounts or actual business data created. See architecture/commercial-completion.md.

## 2026-12-04 · Slice 8C
Added centrally authorized budget ceiling and validity adjustments under existing Owner mandate and signed exchange, with immutable history and department-side conflict checks. No new account or actual financial authorization.

Budget adjustment acceptance: HQ and all three department rollback-only tests passed, all test budgets/mandates/requests removed by rollback. Signed budget directory synchronization verified on all three live routes; all directories empty because no actual authorized budgets have been issued. No money movement.

## 2026-12-04 · Slice 8D
Added reviewed physical wholesale replacement, including partial inspection, exact same-subject linked replacements, unchanged original commitment and completion with historical rejected deliveries. Manga and Merch populated rollback-only tests passed. Corrected unit-price fixture in Merch. Added pending replacement linkage and fulfillment counts. No real stock, authorization or payment persisted.

## 2026-12-04 · Slice 8E
Added narrow partial wholesale closure workflow with supplier consent, independent review, central exact Owner decision, execution evidence and immutable original reserve. No actual legal agreement or financial approval created.

Partial closure acceptance: HQ and both departments rollback-only tests passed; current live signed directories confirmed, zero test business records expected. Supplier refusal and independent abandonment resume the original contract; exact Owner approval still requires actual bilateral amendment verification. Waived quantities no longer shown as outstanding in department UI. No actual approval or payment.

## 2026-12-04 · Slice 8F — closure execution feedback
Extended Manga and Merch signed Owner exchange and HQ observation ledger to close the decision-delivered versus executed-amendment gap. Exact bounded checks, fair retry, immutable terminal receipt, no raw local evidence disclosure. HQ shows confirmed closure, abandonment or no confirmation with observation timestamps in financial decision history. Populated rollback-only source and HQ receipt checks passed, three migrations installed, no lasting business records/mandates, no internal RPC access for ordinary users. Preview builds READY for HQ, Manga and Merch. Production deployment verification and populated signed cross-project/browser acceptance tracked separately; zero live decisions means no actual closure was confirmed. No new account types or privileges. Next: broader contract amendment and exception workflows, then complete core operations, BI and role-specific UX per architecture.

## 2026-12-04 · Slice 9A — Anime core operations / progress
Shifted focus to breadth and Anime. Discovered player only recorded starts despite existing verified interval/report schema. Implemented separate operational checkpoints with 15-second sampling and lifecycle events, monotonic writes, current eligible media and subscriber checks, resume, and actual sample coverage in admin viewing explorer. No promotion of untrusted browser progress to verified BI or HQ source release. Populated rollback-only SQL test passed after fixture timestamp correction; migration installed, ordinary direct RPC access denied, production source empty. Documented remaining trusted interval/reconciliation and browser acceptance. Release from second tracked by exact deployment. No permanent test data or account changes.

## 2026-12-04 · Slice 9B — Anime licensing renewals
Removed blanket repeat-license restriction only for a same-scope nonexclusive completed predecessor and fresh qualified offer with a nonoverlapping term. Added explicit renewal link, inherited quantity, new exact fee and budget, cumulative reserve retained, existing independent authority gates and fresh rights clearance restrictions. Contracts workspace shows eligible renewals separately. Populated rollback SQL test saved in Anime repo and passed, migration installed, unauthorized RPC/direct-table access denied, zero actual business records. No automatic renewal or rights extension; real signed-in and cross-project acceptance still required. Source documentation: docs/license-renewal.md in Anime second. Continue core supplier settlement and expiration visibility before wider amendment edge cases.

## 2026-12-04 · Slice 9C — Anime supplier settlements
Consolidated invoice payment and independent external reconciliation into a focused admin queue and supplier-owned settlement history without another ledger or account type. Exact accepted balances and source-linked evidence, no duplicate counts, no retyping stored transfer facts, conflict and mismatch gates. Added navigation and contract delivery links. Rollback scenario passed after fixing SQL row alias; installed migration, direct transfer-table/anonymous access denied, zero live accepted/executed/reconciled rows. Saved test and implementation documentation. Real provider and browser acceptance pending; no external transfer made.

## 2026-12-04 · Slice 9D — Anime rights monitoring
Custom bi-analytics-engineering skill applied to current rights decision queue, with clear grain, provenance, source freshness, actual dates, no forecasts or fabricated analytics. Added separate rights/publication/linked renewal statuses and attention filtering, exact source offer link, contracts navigation. Populated rollback scenario passed, migration installed, anonymous denied, no actual clearances or test rows persisted. Remaining licensed media/successor, expiry boundary, signed-in and performance acceptance explicitly documented. No new staff or financial authority.

## 2026-12-04 · Slice 9E — Anime viewing evidence integrity
Existing MP4 bytes and browser samples cannot establish independent watch intervals. Built service-only exact final attempt evidence intake and immutable receipt, unioned interval/ending reconciliation, replay protection, explicit local missing coverage, monthly close block for incompletely attested cohorts, retained privacy/release controls. Populated rollback tests passed before/after migration; production source empty. No trusted external observer/provider activated and no real evidence or close fabricated. Real adapter/authentic source, authenticated browser, nonempty HQ release and performance acceptance remain outstanding. Used BI skill, documented source grain and metric coverage.

## 2026-12-04 · Slice 10A — cross-department procurement settlements
Reviewed remaining implementation tracker and existing commercial controls. Ported the previously verified Anime settlement pattern to Manga print and Merchandise, retaining department-specific labels/navigation and separate digital royalty payouts. Added scoped read model, focused queue, supplier history, exact evidence transfer/reconciliation, mismatch handling and links from individual contracts. Both migrations installed; populated rollback tests passed pre/post apply; live accepted/transfer/reconciled counts zero. No permanent test data, financial authorization or funds transferred. Actual bank/provider and browser acceptance still pending. Corrected an unverified Manga admin payout destination before release.

## 2026-12-04 · Slice 10B — Merchandise order support
Added central customer support queue for requests, resolved history and actual payment exceptions, linked to existing orders and fulfillment. Implemented narrowly scoped closure of partial item cancellation with confirmed exact refund and warehouse evidence; no new refund authority, no stock/cash mutation. Populated rollback fixtures passed pre/post migration; live orders/requests/refunds/resolutions zero; anonymous/direct access denied. Saved test and local source contract. Broader remedy/refund authorization, provider and signed-in acceptance remain open.

## 2026-12-04 · Slice 10C — routine duplicate-charge review
Added existing-staff payment proposal and independent finance review for exact full routine duplicate charge within PHP 2,000 cap; service-only confirmation bound to exact reviewed decision and evidence. Support queue status and review forms implemented. Pre-apply regression passed and migration succeeded; live empty counts and access checks passed. Post-apply regression call blocked and remains unverified. No real refund or authority created. Broader customer remedies and external provider/browser acceptance remain open.

## 2026-12-05 · Slice 10D — Anime subscriber remedies
Connected existing plan refund request and billing evidence to independent routine proposal/review queue. Exact future unused and duplicate PHP 200 cases, entitlement update only on approved unused future, active service unaffected; no new payment action. Pre/post rollback scenario passed after correcting fixture SQL alias, migration installed and live empty counts/access checks passed. Real provider, browser and exceptional cases outstanding. No new grants or persistent test records.

## 2026-12-05 · Slice 10E — Manga purchase support
Verified 10D Anime and HQ production READY. Added owned purchase support pages, staff response and reader-confirmed closure, missing payment reports without false entitlement; exact routine duplicate refund review and ledger gate with receipt linkage. Preserved original digital access/earned sale. Corrected fixture enum and transaction-start refund evidence timestamp guard. Populated pre/post migration regression passed, live empty counts and access checks passed. No real refund or permanent fixture. Rights restoration/full digital refund/royalty credit, physical remedies, real provider/browser acceptance still pending.

## 2026-12-05 · Slice 10F — unavailable digital purchases
Confirmed 10E production READY. Implemented proactive affected digital purchase queue and reader unavailable receipt label, narrow full original refund with current rights snapshot and independent rights/finance review. Exact externally confirmed refund revokes purchased entitlement and creates linked original net sale credit in same transaction; original terms govern royalty reversal. Pre/post populated regression and 10E regression passed, live counts zero and access checks passed. No real refund, legal rights change or credit. Real provider/browser, cross-month paid statement adjustment, broader remedies and exceptional authority pending.

## 2026-12-05 · Slice 10G — Merchandise inspected return review
Connected existing buyer return request, delivery and inspection to routine payment proposal and independent finance review, exact item-only refund confirmation and atomic customer request resolution. No automatic stock restock or transfer. Pre/post populated regression passed, earlier cancellation and duplicate-refund regressions passed (including previously blocked 10C test), live records zero and access checks passed. Narrow single-line timely change-of-mind case; additional/defective/disputed/shipping remedies, real warehouse/provider and browser acceptance remain open. No new accounts or grants.

## 2026-12-05 · Slice 11A — executive BI consistency
Verified previous HQ production READY. Applied custom BI skill; inspected actual six warehouse grains and audience gates. Shared publication validation prevents duplicate/mixed/malformed periods from appearing as correct totals; reading and viewing history join existing executive five monthly series, same source/coverage rules. Added ten report model regressions to six existing insight tests and made build run them. Exact preview logs showed 16/16 passed and compiled; current published batches zero, anonymous reports denied. No fabricated data or migrations. Real signed source/HQ exchange, browser, performance and department-local BI acceptance remain outstanding.

## 2026-12-05 · Slice 11B — coherent demo source data
Built Harbor Tales linked source scenarios in Manga, Anime and Merch, guarded local/dedicated project Auth seed loader and HQ importer. All three rollback tests passed with 75 historical purchases/paid periods each and 6 monthly source candidates; captured 18 exact source packets and verified HQ stage/publish/report equality and technical-role denial in rollback. No persistent production records or accounts. Hosted branch creation requires cost approval ($0.01344/hour each); no branch created. Final pre-provisioned mapping test call blocked, so persistent Auth/loader/browser acceptance remains unverified. Demo setup guide records data, limits, costs and isolated deployment rules.

## 2026-12-05 · Slice 11C — local intelligence source repair
Restored missing Anime/Merch closed-month RPCs and added Manga delivered-unit intelligence. All three use current exact approved release and distinct unavailable states. Three populated pre/post rollback regressions passed; no persistent approvals, anonymous RPC denied. UI/model/test build updates committed. Real login/demo installation and financial approval/actual data remain open. No hosted branch costs incurred.

## 2026-12-05 · Slice 11D — departmental financial OLAP
Verified prior department production. Added approved local financial cube source and explorers in all three systems, exact monetary semantics, coverage, member/format slice/dice, calendar rollup/drill and pivot; no new report facts or approvals. All three populated pre/post regressions passed. Live approvals zero, anon denied. Added six model regressions per department. Builds initiated. Persistent demo accounts, real report release, signed-in browser and scale tests outstanding. No paid infrastructure or actual transactions.

## 2026-12-05 · Slice 12A — operational administrator landing screens
Verified 11D Merch READY. Replaced redirect-only admin homes with distinct department workdesks driven by exact operational queue counts, reused existing settlement/rights classifications, restored navigation. Populated pre/post rollback tests passed all departments; anonymous execution denied, no new accounts or transactions. Builds initiated; customer/supplier/HQ UX, actual demo sign-in and browser/performance verification pending.

## 2026-12-05 · Slices 12B–12D — customer, supplier and HQ overview
Built ownership-scoped supplier and customer home summaries across all three departments, direct navigation and dual-role route. All combined populated pre/post rollback tests passed; fixed test fixture automatic account trigger, no persistent records. Production READY Manga ee31e39, Anime 163a681, Merch d113df6. Refined HQ executive decision/coverage and technical staff/sync overview using existing authorized RPCs; added overview regressions to build. No new accounts, payments, or approval. Browser and demo installation still pending.

## 2026-12-05 · Slice 13A — route acceptance and identity consistency
HQ previous deployment verified READY. Pre-change 20/20 anonymous live checks; consolidated department identity routing to fail closed on staff/relationship errors and mismatches, hardened invitation guard. Four route regressions per department, new exact production READY Manga b1cd561, Anime 0c970ab, Merch 7e13c7f. Post-change 18/18 checks. Added read-only acceptance harness with supplied-identity browser matrix, not yet executed signed-in. No permanent accounts or business records, no migration. Remaining durable demo and authenticated verification.

## 2026-12-05 · Slice 13B — Merchandise return sales-credit linkage
Closed exact inspected-return net sales credit atomically with confirmed gross cash refund, deterministic linked receipt and existing request resolution. Conflicting prior credits require reconciliation. No stock or provider transfer created. Populated pre/post tests and prior return/customer overview post-regressions passed, live credits/receipts zero. Merch exact production READY 73a56f8, UI exposes amount and linked evidence. Manga print remedy gap reviewed but not implemented. Remaining real demo sign-ins, payment/media, authenticated browser and company simulation.

## 2026-12-05 · Slice 13C — printed-book remedies
Connected full unshipped cancellation and full inspected unused return to reader support, stock, independent finance, confirmed cash refund, exact net sales credit and receipt. Pre/post populated rollback and earlier digital/support tests passed, live counts zero and direct/anonymous gates verified. Manga production build initiated 08badb1. Scope intentionally routine full orders, not broader exceptions or real provider/browser. No new accounts or authority grants.

## 2026-12-05 · Slice 13D — Merchandise complete unshipped order refund
Verified Manga 13C production READY. Added exact full cancellation workflow including original shipping, independent finance review and confirmed cash receipt, buyer history derived from receipt; no extra stock or sales credit. Existing partial cancellation, return credit, duplicate refund tests passed after migration. Live counts zero, direct receipt and anonymous proposal denied. Merch production build initiated af5588b. Remaining broad exceptions and authenticated demonstration/provider acceptance.

13D release verification: exact Merch production af5588b3d6517a046552a20f13c772edc5f0e594 / dpl_BidqxTcLN4hKoxD865SVQbL5DXPA READY; merch-three-fawn.vercel.app canonical alias assigned, aliasError null. Build completed successfully.

## 2026-12-05 · Slice 13E — exceptional payment intake
Added local exception source and independent payment/finance assessment, exact UTC fingerprint and history, reconciliation-first uncertainty gate. All three pretests passed and migrations installed. Manga/Anime posttests passed; Merch populated posttest blocked by safety check, not retried. Manga/Anime builds initiated; Merch UI committed but production promotion held. No authorization or actual refunds. Central Owner integration and launch acceptance remain.

13E release verification: Manga 96962cd010a0c2ce89e34e79650c086daa78e430 / dpl_CMiXqJehHCEV6VmwcBS2vkyctF3c and Anime e0232604093f442398531541183d632cad54c929 / dpl_CVDQ3sQgamanzDimYBzv1VnuPBXV READY, canonical aliases assigned, no alias error, 18/18 build regressions each. Merch prior 13D af5588b3d6517a046552a20f13c772edc5f0e594 READY and canonical alias retained; 13E UI promotion held. Security advisors reviewed; new findings are private deny-by-default RLS tables and authenticated role-gated SECURITY DEFINER RPCs, consistent with design, not a claim all security advisories are resolved. Merch populated post-install test remains blocked and not retried. Signed-in browser and external payment acceptance remain unverified.

## 2026-12-05 · Slice 13F-A — exact exceptional refund proposal (staged)
Reviewed 13E source schemas and existing trusted cash/billing writers across departments. Found assessment does not bind exact payable amount. Staged dedicated amount proposal and independent finance review, strict source/current assignment/delegation/expiry checks, private minimized packet and linked admin page on all three `slice-13f-refund-authorization` branches; HQ staged private packet validator. Narrow full recorded PHP charge only; uncertainty, partial, previous refunds and applied service outside scope. Read-only SQL expression cases 29/29 (9/11/9), not migration acceptance. Rollback tests saved but not run; exact preview commits Manga 49c49c2, Anime 89e35ac, Merch 4aad101, HQ 9a2f8b5 all READY. No live migration, production promotion, account, mandate, authorization or cash movement. Merch 13E blocked posttest still unverified; not retried. Next verify isolated workflow, then signed Owner refund decision/receipt and trusted writer enforcement. [Contract and exact commits](architecture/exceptional-refund-authorization.md).

## 2026-12-05 · Slice 13F-B — signed exceptional refund decision (staged)
Extended existing verified HQ Owner mandate and fixed project verification with separately versioned refund lane. Added explicit finance disclosure, bounded current directory, exact Owner decision, independent identity and expiry checks, immutable department receipt/replay, local/HQ histories. Routes default disabled; no scheduler, live migration, production promotion, account, grant or payment. Four rollback test files saved; hosted SQL permission denied ephemeral key generation, no permission override or real key used. Full isolated migration and signed acceptance unverified. Exact previews HQ 3a43ff6, Manga 95c4cc3, Anime 92d69b7, Merch b449f28 READY. Next 13F-C trusted writer execution/reconciliation gates, then isolated end-to-end acceptance. Previous 13E Merch test still open. [Contract](architecture/exceptional-refund-authorization.md).

## 2026-12-05 · Slice 13F-C — execution admission, provider confirmation and HQ outcome (staged)
Read live trusted writer definitions, grants and triggers. Staged narrow exact approved command admission (service-role only, unique source and dispatch key, current evidence/authority/expiry), existing writer gates and atomic provider receipt across all departments; Anime narrow approval no entitlement mutation. Separate bounded HQ outcome polling and UI distinguish delivery, claim and provider confirmation. Preserved existing routine gates; competing/declined routine remedies, other exceptional paths and ambiguous/void provider outcomes remain unresolved. No external provider call; claim is not payment. Added four isolated rollback fixtures; not run, no database migration or route enablement, no production promotion. Latest branch commits HQ 2e901f3, Manga 894b826, Anime e84ebcf, Merch a65eb90. Next actual isolated acceptance of staged 13F-A/B/C and routine regression, provider sandbox integration and remaining remedies. [Contract](architecture/exceptional-refund-authorization.md).

## 2026-12-05 · Xendit sandbox checkout (staged)
User registered test account and holds API key/token privately. Added separate slice-xendit-test-checkout branches in all four repos: provider-exclusive existing claim, Xendit v3 one-time GCash checkout, HQ single token-authenticated callback relay, independently verified capture and existing source ledger writer, provider-specific Merch rate quote. Test-only preview and isolated database guards; PayMongo retained. No secret installed, no live/real payment, no provider calls or migration applied. Three rollback fixtures staged but not run. Next isolated DB/preview configuration and real sandbox success/failure/replay/refund acceptance. [Setup and contract](architecture/xendit-test-checkout.md).

## 2026-12-05 · Xendit automated verification
Added actual adapter and HQ callback mocked tests on slice-xendit-test-checkout; mandatory in preview build. Verified 28/28 test cases (HQ 4, Manga 8, Anime 8, Merch 8) from exact Vercel build logs, all four latest previews READY. No Xendit secrets or requests; database migrations/rollback SQL remain unexecuted. All four organizations have only live project and no test branches; no paid resources created. Next isolated Anime test DB first, provider sandbox and ledger replay acceptance, then remaining departments. [Contract/evidence](architecture/xendit-test-checkout.md).

## 2026-12-05 · Xendit school deployment released
User explicitly chose existing production databases/sites for school-only test mode, no warning banner and no extra environment. Read-only payment/claim counts all zero. Applied Xendit checkout migration in all 3 DBs and Merch provider rate migration. Fixed stable lookup test fixture; 3/3 rollback tests pass, postcheck 0 claims/payments and browser execution denied. Nonsecret production flags configured. 32/32 mocked tests passed on four exact production builds; all canonical sites READY: HQ a789cfc, Manga a4e3f0c, Anime 96ad4fd, Merch 11065f3. Merch release-xendit-school from actual old production excludes pending 13E UI; reconcile second before further release. No credentials installed, no actual provider request or real money. Need user to enter Xendit development key and callback token in Vercel, redeploy exact releases, configure central test webhook, test real sandbox transaction. Prior 13F branches not promoted. [Contract](architecture/xendit-test-checkout.md).

## 2026-12-05 · Xendit credentials installed
User authorized credentials; set seven sensitive production variables across four Vercel projects, no secret persisted in repository. Redeployed exact release commits with new environment. All 32 mocked tests pass; HQ/Manga/Anime READY and aliases verified; Merch still building at initial check. Remaining Xendit dashboard Payment Requests v3 – Payment Status URL registration, actual sandbox transaction/ledger verification. Direct API unavailable from agent runtime; no provider call or charge created. [Setup](architecture/xendit-test-checkout.md).

## 2026-12-05 · Dashboard callback compatibility
User's Xendit dashboard reached HQ with authenticated sample Indonesian IDR card payment (HTTP 422 unrelated_reference). Narrow school-only acknowledgement implemented for authenticated out-of-scope PAY/ID/IDR/CARDS/SUCCEEDED events with no LOXADA prefix. No ledger or downstream forwarding; malformed LOXADA references and unauthorized requests still rejected. HQ code fa37065, regression tests a427983; preview READY with 6/6 routing tests. Exact production redeployment dpl_G42uBXfYjJKgoWMbbhPoD37BWjej initiated. Dashboard retest and actual sandbox transaction still required. No secret values stored here.

## 2026-12-05 · Xendit dashboard test passed
User screenshot confirms HTTP 200, ignored_unsupported_channel, 1870ms on actual Xendit Test and Save. HQ callback authenticated and acknowledged the unrelated Indonesian card sample, without payment processing. Production HQ a427983 READY and public alias verified. Reviewed official GET payment and payment webhook docs: examples use cap- and cptr- capture identifiers respectively. Updated all three source adapters to accept either exact UUID-prefixed format after independent provider retrieval; all amount/reference/request/currency/channel checks retained. New regression tests passed 10/10 per department; all three previews READY. Exact production builds requested: Manga 9586c68 / dpl_BCXrNpqQe1AP9LKM8ceAC33WLNvF, Anime 04f02c7 / dpl_Carf6hbqjLvR91mkzXm6JXH6B4MQ, Merch 23c752f / dpl_352ZsiXt8Mrj5FDVxbKKM4pGaPtr. User can perform first actual sandbox checkout via Anime subscriber /portal/plan, Continue to pay PHP200, provider test flow, return and inspect receipt. No provider transaction or refund executed yet. Official docs https://docs.xendit.co/apidocs/get-payment and https://docs.xendit.co/apidocs/payment-webhook-notification.

## 2026-12-05 · First Xendit capture + role-specific workspace navigation
User screenshots show active Anime subscription, 200 PHP paid, Dec 5–Jan 4 PHT. Read-only verification of purchase 48220137-d1c9-4dc5-a7f5-708b75a9b64b in anime_billing.charges: provider=xendit, amount=20000 centavos, currency PHP, confirmed_at=2026-12-05 06:57:13.194 UTC, applied=true, provider evidence present. This is actual provider sandbox payment acceptance for Anime, not real money; Manga/Merch and refunds remain unverified. User noticed Supplier workspace in subscriber nav and requires role-specific UI. Hardcoded supplier tab existed in all three customer navs; database shows one completed linked customer/supplier relationship per department, so do not remove legitimate linked authority. Removed unconditional supplier tab in reader/subscriber/buyer nav; separate Account switch only for an existing eligible linked role (completed -> supplier overview; invited/discussing/accepted -> invitation), fail closed if no/invalid/revoked/declined link; supplier header provides return switch only to dual-role customer accounts. Removed unconditional Back to main account link from supplier overview. Unauthorized supplier operations redirect to customer portal; Manga chapter page and delivery/ack actions explicitly require reader role. Existing standalone supplier application flow and invitation authority preserved, no account/role/data mutation. Merch corrected stale PayMongo-only readiness checks in catalog/orders to selected provider. Role-policy tests added to all three, 19 BI/role + 10 payment tests passed per preview (87 total), all previews READY. Exact production builds requested: Manga 1ff334f / dpl_jZNPC6SgZTC9GxDCgvoZsiRtrfuE, Anime 713e190 / dpl_EQx1yEJnDgZ64qGDAhxdL5oTjwWX, Merch 2796cb7 / dpl_6ZuNkgBmhx5PG5h5D556SN97bbQu. Merch remains release-xendit-school. HQ admin shell unchanged; actual signed-in role/browser verification remains needed. No changes to unrelated refund staging.

## 2026-12-05 · Adaptive UI/UX first slice
User requested mobile and desktop redesigns across all four systems with distinct design, not merely colors. Research contract: [Adaptive UI/UX](architecture/adaptive-ui-ux.md). HQ persistent desktop rail + compact visible route grid, decision/report hierarchy; Manga editorial masthead/section index + compact disclosure, reader shelves and desktop reading/order support pane, supplier publishing/finance grouping; Anime horizontal studio mode navigation + compact viewer bottom bar, real catalog title grids, 2-column subscription management with compact sequential access/payment/history, separate partner navigation; Merch store operations toolbar, product cards with server-derived prices and bag count, checkout address/total split, supplier operations grid. Existing real-data and role/payment logic retained; no new roles, metrics, schema or fabricated product art. Corrected a price-display centavo conversion during review, before production. Existing auth/browser script extended to 320/390/768/1024/1440 and 844x390, nav visibility and target height and cross-role checks; not run: local runtime DNS cannot reach deployed domains and signed-in role credentials not available here. Build/regression acceptance is not visual acceptance. All staged on slice-adaptive-ux.
- HQ d2ba92b, preview dpl_CHPvSZXkwLjfecKXFn6KDimqZSqq, production dpl_2rg5FUnamHzK3QY5B2ezb3JQvwf8 READY, alias verified, 26/26 tests.
- Anime 23a8927, preview dpl_AP6ta4QBDrJcxoZQ1g3Qct7f7QhX, production dpl_2VUTZHLSFRXZo46BXmvpXpCcbH3U READY, alias verified, 29/29 tests.
- Merch cf03e09, preview dpl_9nV1Fej6e2B1ty3UCYMMKw7N2hk2, production dpl_ByKfaQqVR2G8HUD2Nmy4AsS6684g READY, alias verified, 29/29 tests. Payment-only release baseline retained; do not overwrite withheld second work.
- Manga initial 81fa127 preview dpl_4XeqqYdKe55wwubuprvFxKaeWhMJ READY; final supplier nav e85f29e staged but no exact preview, Vercel 402 api-deployments-free-per-day, retryAfter 86400; do not circumvent or purchase. Prior production remains 1ff334f. Need build latest and release after quota permits. No credential, schema or payment changes. Next: signed-in six-viewport visual/browser audit all roles, full detailed screen/forms/BI responsive pass and correct any overflow/focus, Manga exact build/release. Actual Anime sandbox capture previously verified; Manga/Merch captures and refund acceptance remain pending.

## 2026-12-05 · Additive school demonstration data (no reset)
User canceled deletion: retain all 32 accounts, roles, passwords and existing records; add requested five-per-role demo roster and varied business data. Planned 70-email roster overlaps 10 existing identities; 60 missing names (HQ 8, Manga 18, Anime 16, Merch 18). Do not rename/reset the overlapping existing logins without separate instruction. Auth Admin API is required for login-capable users. An expiring fixed-roster Edge Function provisioning approach was blocked by tool safety checks for HQ and Anime; the two deployments that succeeded in Manga and Merch were never invoked and immediately replaced with inert HTTP 410 handlers (version 2, JWT verification retained). Do not retry or route around that restriction. No account creation, deletion, password or minimum-length changes were made; read-only postcheck confirms 4+9+11+8=32 identities remain.
Actual additive source data successfully committed and reverified in current school databases:
- Manga: 9 school-demo messages in 3 existing supplier relationships, 4 supplier applications (2 pending, 2 needs_info). Existing application and messages retained.
- Anime: 12 school-demo messages in 4 existing supplier relationships, 5 applications (3 pending, 2 needs_info). Via existing trusted billing writers: sub1 pending, subscriber2 active 30-day subscription, subscriber1 active plus paid future renewal. Three synthetic PHP200 charges use provider school_demo and explicit no-external-payment evidence; no real Xendit request. Existing dragon Xendit charge and period preserved and verified. Three applied school_demo charges and one applied Xendit charge after seed.
- Merch: 9 school-demo messages in 3 existing supplier relationships, 4 applications (2 pending, 2 needs_info).
Total 30 new messages across 10 existing threads, 13 new applications, 4 Anime purchases including 3 applied synthetic charges and one pending. No fabricated headquarters publication, no invented media assets, no fabricated inventory/order fulfillment; Manga has 0 editions, Merch has 0 approved offers, lots or shipping rates. Need real demo catalogue/stock source setup and supported Auth Admin provisioning before full role scenario acceptance. Existing accounts and prior financial records are untouched except additive source records. Synthetic records may appear in current school dashboards; never represent them as cash.

## 2026-12-05 · Adaptive detail workspace implementation
User set aside account provisioning and requested continuing system implementation. Implemented conversation-first relationship detail with correct focus/DOM order, department-specific desktop context, responsive message log, forms/contract review touch targets, HQ report filter reflow and local technical-status table scrolling. HQ navigation no longer depends on assumed header height. No auth, role, payment, or business-data mutations. Manga 16f91ce slice-adaptive-ux, Anime f03770c second, Merch bbdd3f3 release-xendit-school. HQ source in this commit. Prior Manga daily deployment quota remains a release constraint; check exact builds before promotion. No signed-in browser acceptance claimed.

## 2026-12-05 · Detailed adaptive releases and subscriber checkout recovery
User requested continuing implementation, with account provisioning set aside. Verified exact source commits and deployed the preceding detailed adaptive changes to production:
- HQ bca4492 / dpl_BzmkLju3vES44CKxsxmQLNQYbASQ READY; canonical admin-nu-rose.vercel.app resolves to this deployment.
- Anime f03770c / dpl_E72U9eP3W88LYA648u3tQXKZtt7z READY, then superseded by recovery release below.
- Merch bbdd3f3 / dpl_GyTV8YLkLKfw5zdHWQjTbLbRRxP1 READY, canonical merch-three-fawn.vercel.app confirmed. Existing withheld exception work on second untouched.
- Manga 16f91ce / dpl_GfE23toELSx1bi7raVUVxj76JJFb preview READY. Existing production 1ff334f remains. Prior explicit daily deployment limit with 86400-second retry not bypassed or retried this turn.
Anime: added service-only owner-scoped read snapshot (hosted migration 20261205110548; source file sorts after existing bridge), pending receipt Check payment status action. Reads only a locally bound payment request, verifies exact request identity/amount/method and provider SUCCEEDED, independently GETs and verifies capture, calls existing idempotent source writer with the same arguments as callback. No new checkout, refund, cancellation, or provider write; unbound/ambiguous/failed/expired remains held. Official Xendit API docs get-payment-request and get-payment checked. Database postcheck: browser/anon execute false, service role true, 27 existing owned states matched, zero wrong-owner results; rollback fixture verified pending/unbound, uncertain claim, exact binding and wrong-owner rejection; zero persisted checkout claims and unchanged 27 purchases after rollback. Four additional mocked recovery tests, 14/14 payment tests in exact READY preview dpl_8XSaS1b6vshGTbQqFi4jaQnKKtGJ; release f4de155 fast-forwarded second, production dpl_2Kq4rGLbg8N7WUyQxHMhn22kmAzW READY and canonical anime-rust-zeta.vercel.app verified. No account or business record changes, no real provider calls performed by this turn. Actual signed-in recovery and sandbox capture acceptance still needed. Next port recovery to Manga/Merch using exact order ownership and late-payment/refund/stock gates, then evaluate unbound request and expired-session resolution; do not blindly recreate uncertain claims. UI signed-in visual acceptance remains outstanding. [Recovery implementation](https://github.com/hebratech01/anime/blob/second/docs/xendit-checkout-recovery.md).

## 2026-12-05 · Extend checkout recovery to Manga and Merchandise
Continued existing implementation with account provisioning explicitly set aside. Confirmed hosted order writer semantics: Manga pending/expired order -> availability, rights and stock recheck -> fulfilled/committed or refund due; Merch awaiting_payment/expired order -> existing provider/amount verification, stock release/reallocation or refund due. No new source payment writer and no override of those gates.
- Manga service-only owned-order snapshot public.book_xendit_recovery_snapshot, hosted migration 20261205111440; Merch public.merch_xendit_recovery_snapshot, hosted 20261205111445. Both require exact order owner and active customer role, staff excluded, exact Xendit claim amount equals order total, no live claim; Merch requires Xendit order provider. Both anon/authenticated EXECUTE false, service_role true, unknown returns null. Both hosted projects had zero orders/checkout claims, so populated database acceptance was not claimed.
- Customer pending/expired order Check payment status action with two provider GET validations and same existing writer evidence as callback; existing amount mismatch, stock, eligibility, access and refund paths retained. No new charge/cancel/refund, no reopening expired reservation without writer checks, no automatic claim deletion. Provider documentation GET payment request and GET payment verified. Mock tests cover exact bound recovery, wrong owner/unbound/no new charge, mismatched amount and identity, provider state, replay and expired order routing. Manga 87cdfbb on slice-xendit-recovery preview dpl_8qLh9MxwAAu8a63BvYw8kUPe1a4n READY, 15/15 tests; existing production remains 1ff334f, prior explicit quota retry interval not bypassed. Merch 9988d31 preview dpl_3SJgWm1acpZJpj2QoUabrRmugQLo READY, 15/15 tests; release-xendit-school fast-forwarded from bbdd3f3 and production dpl_FBD4ABQ7pnCrgSrBFNaCGHtUsbsU requested, queued at first check. Verify exact production alias separately. Withheld Merch second unchanged. Actual signed-in provider recovery, real Manga/Merch sandbox checkout, populated late-payment and refund acceptance remain outstanding.
- Next: provider-confirmed terminal/unbound checkout reconciliation, refund execution/reconciliation and staged exceptional paths; avoid blind recreation of uncertain checkout claims. No account or persistent business record mutations, no real provider calls performed.

## 2026-12-05 · Larger implementation batch — checkout outcomes, refund discovery, reconciliation workspaces
Account provisioning remains set aside. Confirmed earlier Merch recovery production 9988d31 READY. Implemented provider-reported pending/accepting/authorized, ended (FAILED/EXPIRED/CANCELED), unknown and verified success distinctions in all three departments. No automatic retry, stock release, claim removal or financial write for non-success. Xendit official request status docs checked (https://docs.xendit.co/apidocs/create-payment-request). Exact previews Manga 676e46a dpl_9UYjz4ff7geazG6a3jUrwwFUePjy READY 15/15; Anime 8b0b041 dpl_7LXVVYbnL92LjKA3mGBaEKSZp8FD READY 14/14; Merch 49bb887 dpl_2EhwTZQTP37LaqjRMYTroxNLcMhX READY 15/15. Anime and Merch production exact commits READY and canonical aliases confirmed: dpl_tEkcwcFi6mo593RfgVzxagNquNgg and dpl_5gQ569dSKVG6qNMVmfzdQkPLYyaF. Manga prior production quota interval remains untested this turn; staged work retained.
Anime routine refund reconciliation first staged f9d06cd, preview 18/18. Extended to automatic discovery via provider GET /v3/refunds?payment_id=... with exactly one matching local reference, bounded list, independently GET exact refund details, preserve original approved amount/charge/current finance authority and independent proposer separation, no new refund dispatch. Confirmed official v3 GET/list docs https://docs.xendit.co/apidocs/get-a-refund and https://docs.xendit.co/apidocs/list-refunds-for-a-payment. Reconciled terminal status branch into refund branch 630e327, preview dpl_8mUTpHrRDsuCrn2pF46ZpG5WVTDP READY 20/20. Refund migration not installed; positive DB approval/provider sandbox evidence still pending, existing approved refund count zero. No actual refund issued.
Added department read-only Payment checks workspace on slice-payment-checks. Source is payment_bridge.checkout_sessions joined to respective order/purchase, categorized missing source, terms mismatch, unbound, awaiting confirmation or no longer pending. Current delegated payment/finance admin guard, authenticated RPC with explicit auth.uid scope, anonymous denied; 25+lookahead, counts, refresh, no customer identifiers or checkout URLs, no provider calls or writes. Initial build failed TypeScript BigInt literals targeting pre-ES2020; fixed constructor syntax and all exact previews READY. Manga 4f15e0c dpl_4CjC2YLsUTwXCPwX969xv3sPTifR, Anime b340756 dpl_3Juu7ywPnNUsswwJ8LQVc3AXbq, Merch 393fdb3 dpl_EPnYPWrSbsyxP2vFRFiCoEFpcKfi. SQL function installed in all three existing school databases (hosted migration Manga 20261205114606, Anime 20261205114612, Merch 20261205114617). Verified anon execute false, authenticated execute true, zero claims and zero currently payment/finance-delegated staff per department; transaction-local denial checks across existing identities passed in all three. Positive populated/authorized queue acceptance and signed-in browser audit not possible from current state; no roles granted or account data changed. Do not label empty or denied as verified operational workflow. Queue UI remains staged. Need integrate Anime queue with staged refund branch without losing either, and Manga release when quota permits. 
Next larger batches: authenticated positive workflow fixtures via supported isolated environment, provider-confirmed uncertain-claim recovery (never blind duplicate checkout), original-payment refund dispatch admission and outcome reconciliation, Manga/Merch exact routine refund integration, signed exceptional decision branches reconciliation, cross-dept reporting and end-to-end UX. User requested more related tasks per continuation, prioritize completing tested vertical flows rather than repeated superficial status edits. Keep existing school payment test-only and preserve data/authority gates.


## 2026-12-05 · Backbone integration and normal-flow evidence
User approved backbone-first direction and continuation; account provisioning remains set aside. Compared branches by actual common ancestors. Manga second 1ff334f -> adaptive 16f91ce -> recovery 87cdfbb -> terminal 676e46a -> payment checks 4f15e0c are a linear fast-forward chain; preserved prior Manga production quota restriction. Anime merged refund reconciliation 630e327 and payment checks b340756, retaining both branches and resolving only shared refund page navigation, into slice-backbone-integration 51620ffff28770337a0f4859a25f2ad3a4a7cef7. Merch merged payment checks 393fdb3 (descends from school release 49bb887) and second dae608b (withheld exception work), four nonoverlapping files, into slice-backbone-integration ec86fc8cde62bbf31e4c2756f409c4001befa140. Both merge parents verified reachable; no force push or production promotion. Exact Vercel previews READY, Anime dpl_8DgqdgnMGTG3DpKpxvtn6i6cbnZL with 20/20 payment tests, Merch dpl_8fSug5vRf5XhWVXxP7epa1sfsbHG with 15/15 payment tests; build completed. Anime refund migration and Merch previously blocked positive exception regression remain outstanding, not retried. No real payment or authority created.
Added four operator-only read-only SQL evidence checkpoints under tests/backbone-readiness. All 56 checkpoint queries executed successfully against the corresponding existing databases: 15 Manga, 14 Anime, 13 Merch, 14 HQ. Ten supplier applications in each department; zero staff role rows, commercial delegations, executed contracts or accepted delivery/settlement joins; no Manga orders/editions, Merch order/offer/cost records, or Anime media/rights/viewing. Anime 27 purchases, 26 applied exact PHP200 charges linked to owned periods, all 26 school_demo; zero Xendit linked charges in current database. HQ zero published batches, six fact tables empty, no proposals or Owner mandates. This differs from earlier diary observations; cause unknown, no restoration or data changes made. Counts are evidence checkpoints, not workflow acceptance. Next: prove ordinary Manga digital and print, Anime licensed/commissioned, Merch wholesale/manufactured lifecycles using authorized isolated or properly provisioned school test identities, then report transfers and cross-department decisions; defer unrelated exception expansion. See tests/backbone-readiness/README.md. No accounts, records, grants, schemas, or live deployments modified this turn.


## 2026-12-05 · Manga backbone — normal digital and print publishing handoffs
Continued user-approved backbone-first direction. Reviewed current Manga source and live RPC definitions. Found two concrete gaps: digital chapter delivery permissions and release approval required trusted operator-only inserts, and print qualification joined r.qualification_id even though creator submission intentionally leaves it null and the separate qualification UI excludes creators. Corrected the eligibility design to preserve verified creator application-only qualification, current exact publisher qualification, confirmed identity and current active supplier role. No new role or extra creator qualification.
Staged the normal-flow digital lane on slice-manga-core-publishing (descends from Manga payment checks 4f15e0c). A delegated rights reviewer opens exact current title, work mapping, volume and ordered chapter page counts; existing supplier upload is scoped to the owner and same verified application/qualification fingerprint. A delegated rights/finance reviewer verifies the complete ordered manifest, price/tax, standard 80/20 terms, continuing worldwide web rights, external editorial/finance evidence and separate named publisher; existing atomic publication consumes approval and rechecks current authority. Unpublished revocation closes permissions while preserving history. Editorial queue holds invalidated approval; owned supplier history reports source-derived page counts and publication status. Existing legacy approvals/delivery route preserved. New titles reuse shared print work key, existing matching title needs explicit mapping. This is narrow worldwide image/text delivery; no EPUB conversion, actual content preview, verified public credit attribution, broader territorial rights or new financial authority. Final source f2633ced5da43afa9bb27443cd5a7786deb09bb9. Prior intermediate malformed regex replacement was corrected before final commit; structural check confirms 12 unique functions and balanced function delimiters, not SQL migration acceptance.
Verification: exact Vercel preview dpl_5wVZC69Kk8fufeeQocL9LYgecogL READY, 15/15 Xendit regression tests shown in logs. Four new input parser tests run locally against exact source/test blobs verified by Git SHA, 4/4 pass (ordered pages, bounds, centavo money, Manila date). Two SELECT-only EXPLAIN checks against live existing source tables parsed eligibility and fingerprint expressions; no positive matching rows or full migration tested. Two isolated rollback fixtures saved: digital supplier title to chapter submission, independent approval and publication, paid library/reading, 80/20 earnings and ownership; print quote to review, contract, acceptance, stock, settlement, purchase, dispatch, delivery and matched cost. Neither database fixture executed: no disposable fully migrated database available, local Postgres unavailable and package registry DNS failed, no paid resource created. Current live staff roles/editions/orders/delivery permissions/contracts remain 0. No live migrations, account changes, roles, real transactions, or production promotion. Do not treat preview build or parser tests as positive workflow acceptance. [Implementation contract](https://github.com/lozadatech01/mangalightnovel/blob/slice-manga-core-publishing/docs/digital-publishing-workflow.md). Next verify migration and both isolated scenarios, review content quality/credit source, and confirm actual browser workflow before release; then apply same core handoff analysis to Anime licensed and commissioned content and Merchandise wholesale/manufacture. Preserve prior integrated Anime/Merch branches and exceptional refund staging.


## 2026-12-05 · Anime backbone — approved briefs, accepted media and publication
Continued backbone-first after Manga. Audited Anime source against the installed database; existing episode scheduling/withdrawal and approved-brief assignment RPCs had no reachable operational UI. Restored /admin/rights/publication and /admin/supply-work/briefs, using server-side verified staff identity and existing service-only RPCs, with direct navigation from control room, supply, contracts and rights. Supplier activity links to executed contracts and settlement. Assignment is limited to existing approved briefs and current qualified producers, not new commission authorization. Recovered three exact historical migrations from the installed ledger, staff foundation 20261106124822, episode publication 20261202081051, approved project briefs 20261202081112; not reapplied. Other historical version drift remains, clean rebuild not certified. First commit 7f7d43f48daccc347a25e929c6c5f52a99396c44; preview dpl_CxTs8wR2vE9oV9LLA3M1hSHkQVSV READY.
Staged accepted-media intake on the same branch slice-anime-core-content, head 9528885450594726e2b32828c47e2dc26ab1cdfe, based on integrated 51620ff. Exact accepted contract delivery deep-links to /admin/rights/clearance; SQL in supabase/pending/accepted_media_clearance.sql deliberately NOT installed or numbered as a migration (Supabase CLI and local Postgres unavailable). Draft requires current supplier/application/qualification and submitted revision, independent delegated rights staff, one accepted version, executed contract, precise private Storage MP4 object/version, independently verified rights/QC/web/service/scope references; license country codes must be explicit and within offered countries/dates. Uses existing contract and clearance tables, records reviewer/delivery receipt, does not publish automatically. Existing renewal route preserved; renewals, replacements and ambiguous territory mapping excluded from the new normal lane. Commission legal scope and title/episode identity remain independently reviewed evidence, not inferred from free text. Existing trusted operator media upload/inspection and approved brief creation remain separate outstanding handoffs. No new role, rights authority, account, commercial record, schema mutation or real payment. Pending UI fails unavailable until RPCs are installed; full role, object identity, accepted contract, migration and browser regression require isolated test environment. Viewing interval provider adapter still absent.
Verification: exact latest preview dpl_8ueyZMpCfDo7c2ron42jk5rQmstK READY; 20/20 Xendit tests from build log and 4/4 local pure input tests verified exact Git blob hashes. Three new routes present in build. Live read-only check: 0 staff, contracts, brief approvals, media clearances or scheduled decisions; 26 paid periods. Manga head f2633ce unchanged; latest preview still READY. No production promotion. Implementation contract docs/content-circulation.md in Anime branch. Next: close corresponding Merch normal procurement/manufacturing handoffs; verify all pending source/database changes in an isolated fully migrated environment; demonstrate authenticated ordinary transactions and reporting without inventing payment/media/authority evidence.


## 2026-12-05 · Merchandise backbone — manufacturing briefs, stock intake and retail publication
Continued user-approved backbone-first work. Compared integrated branch ec86fc8 and installed Merchandise RPCs. Existing product queue/decision and manufacturer brief assignment were absent from the operational UI. Restored product publication/pause/withdrawal using the authenticated merch_product_queue and merch_product_decision with exact expected revision, idempotency key and reason. Restored existing approved manufacturing brief assignment through verified server staff identity, and connected supplier activity to executed contracts, delivery and settlements. Sample acceptance does not create retail stock or authorize bulk procurement; separate bulk commitment and approval remain required. Recovered four exact installed SQL migrations missing from Git: 20261106124849 staff foundation, 20261202081005 product release, 20261202081030 approved project briefs, 20261202081408 daily commercial review. No reapplication; other filename/version drift still needs clean-rebuild reconciliation. First commit fc32dd55d96925c340a6f2c01bedd304d8be2fbd preview READY.
Staged /admin/inventory/intake and exact contract delivery link in slice-merch-core-procurement head 13fe148d6ff68d1f8be34ec8067bf2a440452f72. Pending SQL supabase/pending/accepted_stock_intake.sql is NOT installed/numbered. Narrow ordinary lane accepts fully inspected, accepted and owned wholesale/bulk goods, current independent acceptance/finance and warehouse delegation, exact contract and inspection, original acceptance timestamp, actual ownership and eligibility references, independently verified landed cost at least accepted payable, deterministic original lot ID, cost and intake receipt recorded atomically. Existing stock and contract triggers remain. Exact retry returns same lot; conflicting/legacy receipt requires reconciliation. Separate rights/finance retail terms action reuses original approved terms writer; publication separate. Partial/rejected/sample/legacy receipts and correction paths excluded. Supplier scope, title/category, ownership and cost evidence must be independently checked; not automatically inferred. Shipping rates, warehouse authority, approved brief creation, real carrier and payment evidence still require actual source inputs. Existing auth records unchanged.
Verification: exact latest Vercel preview dpl_HP277diuRsFEkia3T6hMs5Fk9qyW READY; 15/15 payment tests shown in build log. Four new local input/state tests passed against Git-verified source/test blobs 39ff9343ffeb09a76f2ecec8045a9d9fd72f3c81 and e36af21d2eeb45557ef4d4182294f48fe552103b. Read-only live evidence: 0 staff, contracts, stock lots, offer terms, shipping rates and orders. No positive populated database/authorized browser or complete supplier-to-buyer circulation tests executed; local Postgres and Supabase CLI unavailable. No live schema, authority, accounts, transactions or production promotion. Next: verify pending migrations in an isolated environment, inspect HQ source-to-consumer/report-and-decision chain and deployment/rebuild consistency. Do not equate preview build with end-to-end acceptance. [Procurement circulation contract](https://github.com/padregandatech01/merch/blob/slice-merch-core-procurement/docs/procurement-circulation.md).
