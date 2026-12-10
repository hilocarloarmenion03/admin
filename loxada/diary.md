Warning: truncated output (original token count: 46096)
Total output lines: 748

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
Extended Manga and Merch signed Owner exchange and HQ observation ledger to close the decision-delivered versus executed-amendment gap. Exact bounded checks, fair retry, immutable terminal receipt, no raw local evidence disclosure. HQ shows confirmed closure, abandonment or no confirmation with observation timestamps in financial decision history. Populated rollback-only source and HQ receipt checks passed, three migrations installed, no lasting business records/mandates, no internal RPC ac…25096 tokens truncated…ing school-only dispatch and delivery RPC using an eligible demo store-admin context. Exact allocation f27a09ec-793e-49d8-8782-f357f9f7d80c: one dispatch and one delivery, each one unit. Total on hand 21, outstanding paid allocations zero, payment events remain two. No physical shipment. Browser acceptance still outstanding. December 7 Manila daily close remains open until the day ends.
- Anime: HQ temporary payment authorization 7664f05e-5bbc-48b3-a0fe-c1d45c76f4d4 received applied receipt; original pending refund 133bd947-61e3-4ca5-bb31-145c7a2ca5a9 for PHP 200 unused future renewal progressed through payment operator proposal, distinct finance reviewer approval, and matched internal school-only confirmation (replay tested). Future period terminated at start; four current subscriptions unchanged. Permission expired and verified inactive. No real refund/provider call.
- Anime accepted Glass Ferry license delivery aff0370c-91b7-47b8-8531-ecfc12389dad settled for PHP 2,250 under original simulated contract/invoice. HQ grants bb4668c1-d274-4131-88b8-820e28f6b548 and c417d909-4762-4c62-9f02-12508bd12d66 both applied via signed authority exchange, expire December 7 14:20 Manila. Distinct payment operators recorded execution and reconciliation via existing RPCs; self-confirmation rejected, matched amount/provider/time verified. Supplier workspace rollback test: own reconciled amount visible, unrelated licensor sees no record, internal execution provider hidden. Explicit classroom roleplay, no funds, external transfer or new rights. Both revocations requested via HQ executive and technical admin; first observed inactive locally, second queued at time of documentation, short expiration is fallback. No new roles or frontend release.
- Checked source engagement packets June–December for Manga and Anime: none available for approved opportunity evidence. HQ zero proposals/outcomes, one financial batch, zero subscription/reading/viewing facts. Current December not complete, previous engagement not approved, and small cohorts must stay withheld. Do not invent history or relax privacy. Next implementation should provide a legitimate evidence readiness and non-numeric opportunity route only if approved business rules allow; current numeric proposal route needs source coverage. Exceptional refund HQ handoff, producer/bulk delivery, monthly reporting, authenticated UI and concurrent load acceptance remain open.


## 2026-12-07 · Cross-department core circulation: develop, review, repair, repeat
- Catalog readiness introduced as a distinctly non-metric feasibility evidence basis in Manga, Anime and HQ. Live migrations: HQ 20261207061848, Manga 20261207061929, Anime 20261207061934; exact committed migration files, original published engagement pathway retained. Current listed books and cleared scheduled Anime titles can be selected for research only; no popularity or rights/commitment claim. Frontend production builds verified READY on canonical domains: HQ 7f55c178131124fef8adac39d6e67f88ef78d602, Manga e42c9f221f958030813ea2f5f6e3d51bfbf55a0e, Anime a648350861b5a23d0addf569843f617fe34d410e. No new account types. See opportunity-reviews.md for operational contract.
- Exercised both live signed opportunity chains with existing school-only data: Tide Clock (Manga case b69035a6-7719-45df-a262-38aff42749c4, HQ 35578be3-0a31-4594-9d1d-4e7b5319eca0) and Glass Ferry art print investigation (Anime case 7fd86e0b-9bae-4453-bf9c-345a901beae2, HQ 27b8870f-41b2-4448-b2dc-bb4ae2ecaa1f). Local proposal review by distinct admins, source exchange exact intake, HQ investigate decisions, independent release, receiving acknowledgment and independently reviewed findings, source feedback and HQ import all verified. Both conclusions needs_information, rights/quotes/specifications/demand not established. No actual spend or production authorization. HQ had only one audience-authorized executive; trusted operator granted a second classroom executive two temporary audience permissions plus disclosure scope inside one guarded transaction (10 confirmed demo accounts and zero numeric reading/viewing facts), ended both audience grants and revoked disclosure before commit. Four short department disclosure grants used ordinary HQ request/application/exchange; all revocations queued, three applied and one Anime findings revocation still awaiting receipt at check; automatic expiry Dec7 14:50:49 Manila. No lasting additional HQ reviewer authority.
- Actual populated findings import failed on ambiguous id in hq_opportunities.import_receipt; fixed live and committed exact migration 20261207063436 (d2782f57a868d40300078dd94bb01980644b1e73). Rollback exact replay twice passed; conflicting findings rejected. Subsequent signed retry delivered both reviewed findings at 14:36 Manila; result_current=true and acknowledgments recorded for both. Separate rollback verified extra forged metric rejected, direct intake private, technical admin case detail denied, stale source suspends release. Security advisor check retains existing private RLS-no-policy and authenticated SECURITY DEFINER warnings on source projects; no blanket clearance. No browser-authenticated QA claimed.
- Remaining: legitimate follow-up revision and rights/quote gathering after needs_information; investment commitment/execution/outcome lifecycle; exact Merch Dec6 inventory report exists locally but inventory_export_candidate is null without source export permission; monthly close, exceptional refund HQ handoff, producer/bulk completion, actual Anime release and browser/concurrency tests. Do not fabricate reports or bypass controls. Documentation-only and receipt migration commits do not require new frontend code deployment.


## 2026-12-07 · Freeze core completion and close reporting gap
- User requested a finite finish line, not expansion into optional tasks. Added loxada/v2/core-completion.md (47fe80caa646be83e19f856ee357ec82ac32e194) with five essential loops, existing evidence and remaining acceptance; do not treat legitimate pending business states or calendar cutoffs as code defects.
- Completed existing Merch Dec6 Manila inventory summary handoff: one actual simulated stock ledger row (24 received, 2 dispatched, 22 on hand, 1 reserved, 21 available, valuation PHP 2,750). Exact scope manifest and school-only trusted operator review; source permission e8be898c-57e7-4f88-9944-1534c504f26d, digest 975ac392e391c0ada44bfe209d4e4b05e2637b862c0fe1a24e3ef3e019f8a7fa, expires December 21 15:13 Manila. Signed HQ transfer staged accepted first attempt, publication confirmed Dec7 15:14 Manila. Existing audience-authorized executive RPC returned exact report; technical admin denied via rollback. All accounts confirmed demo, no fabricated history, no physical inventory claim; operator-mediated source release/registration/publication, not a fresh staff UI workflow or independent human review.
- Prior two settlement and four disclosure revocation receipts all applied; Anime zero active payment and disclosure delegates. Paid subscriber pre-release playback denied in rollback, actual Glass Ferry release December 13 Manila unchanged. Positive paid playback still requires legitimately released episode. No new schema, accounts, features, or frontend build; production data/report and documentation only. Remaining P1 is bounded by core-completion checklist; browser QA, eligible month-end evidence and actual commitment execution when supported, not optional work.


## 2026-12-09 · Manual QA: Manga author/publisher progressive disclosure
- Screenshot showed cramped overview, two-row stretched title panel and always-visible print/settlement cards. User requested secondary navigation and focused visibility.
- Manga commit c9e3b0fe0e2e03233cfb1add15312cd5888ec2a0 adds route-based Overview (Activity/Account), My titles, Messages, Publishing (Print quotations/Print contracts), Finance (Royalty statements/Digital payouts/Print settlements). All existing route destinations retained, including linked supplier roles and customer navigation. Responsive horizontal navigation with active states and 44px targets.
- Overview focuses on title counts, direct Add a title, links to actual draft/submitted filters, and compact account/message activity. No empty stretched finance panels. Title list uses real draft/submitted filters for current page; no invented published status, archived messages, or earnings. Navigation test checks all existing routes exactly once and current group. No business data or backend changes. Production deployment dpl_8ACdGEE4pygteErb42Eb8FCrohf6 requested; verify READY/canonical before claiming release. Author and Publisher share the revised shell; other roles/systems unchanged in this batch.


## 2026-12-09 · Manual QA: visible affordances and application states
- Author application screenshot exposed ambiguity: status looked like a chip/control, approved record had no explicit read-only mode, and the next action was not visually prominent. Manga commit deee0c81106f391348b5f077c8d83de24e790b54 separates status, feedback and submitted record, makes verified next step Go to my titles the primary real link, and offers editorial contact only when a relationship exists. Locked record uses plain labeled values and lock/read-only indicator, not disabled-looking inputs. Pending/rejected/suspended/unavailable do not expose editing; needs-info/new retain existing form and submission action. No permissions, data or business logic changed. Supplier-panel state tests added to existing build suite. Production deployment dpl_dVKkBNy7Ggc1ChFeAi8hj4SvWEDR requested; verify canonical readiness. Author and Publisher share application page; other roles not modified.
- Cross-site design principle for subsequent manual QA: make content and actions distinguishable without hover; actions have recognizable buttons/links and focus states; status indicators are not buttons; records use semantic labeled text, editing uses real labeled fields; current state and next action precede historical details; preserve permission and workflow semantics, no dummy controls. Apply progressively as existing screens are tested, not a new core scope.


## 2026-12-09 · Author workflow and prerequisite guardrails
- User identified confusing repeated onboarding, visible unavailable actions and blocked private content preparation. Manga commits 816e3be7eefccfd058fc5045d9bc7a04b0e5f5da and 9d284042b06f0c209373bb4c24a011a6f0f2490f implement state-based author navigation and private manuscripts. Verified authors land on My titles; application is a qualification record in account menu; unverified authors see Getting started and Messages. Existing read-only financial history is preserved. Pending applications offer status refresh. Actual verified owner checks remain at server and database boundaries.
- Recurring title workspace: Details (name up to existing backend 160-character limit, content type, language, automatic supported format), Content (private pages by volume/chapter/page, image or text, edit/remove and preview), Publishing rights, Delivery & release. Existing formal rights and independent approval workflow remains; no publication without authorized release. Current digital route supports worldwide web rights and page images/text only; explicitly disclose PH-only digital restriction and unsupported EPUB. Drafts freeze on rights submission; explicit new draft revision preserves official delivery history. Staff sees only submitted outline counts, not private pages. Exact eligible undelivered prepared pages are counted and delivered in batches of up to ten without re-upload, using existing immutable chapter_assets and plan. No new accounts or operational sample data.
- Production migrations 20261209024424_author_private_manuscript_preparation, 20261209024440_author_private_manuscript_service_boundary, 20261209025139_author_prepared_delivery_ready_counts committed with exact ledger statements. RLS enabled on private page table; no direct client access; service-only owner-checked RPCs and staff-only outline. Three rollback tests passed: verified author text draft, unauthorized/unverified actors and direct client denied, stale writes rejected, submitted freeze, no unauthorized transfer; staff draft outline withheld before submission, exact authorized text transfer/replay, wrong volume/digest denied; accurate prepared-delivery eligibility disappears after send. Test transactions rolled back, including temporary rights delegation. Actual image storage upload and authenticated browser QA remain outstanding. Security advisor includes intentional RLS/no-policy private table pattern. All five department admins currently have no active commercial rights/finance delegation; do not grant permanently without authorization. Existing HQ authority workflow is needed for actual editorial review. No rights waiver, no cover publishing/EPUB/new multi-edition model. First production build 816e3be verified READY at canonical URL; final refinement 9d28404 deployment dpl_BHRgWt4UPB395citYEeTucJNxeN4 requested, confirm final alias before signoff. Details in Manga docs/author-workflow.md.


## 2026-12-09 · Manual QA: author content studio visual hierarchy
- User screenshot: visually flat database-style page with three numeric fields, default file input, competing actions and too many nested cards. Studied Nielsen Norman Group visual hierarchy, scale, contrast, grouping and progressive disclosure; GOV.UK one main action principle. Manga commit 69720ac05eacb3705d4c6b6a692831d0ba98fe11 replaces the title shell and content studio with clear title/step hierarchy, manuscript outline, volume/chapter/page links, advanced numeric jump disclosure, focused image picker with local preview, writing canvas, contextual save/next page, read-only status and secondary progression. Existing save/remove/delivery APIs and permissions retained; no database mutation. Existing first page is available immediately. Creation links open an empty position; persisted on save. Mobile stacks outline and canvas. No drag-and-drop or autosave. Unsaved edits have a visible indication and unload warning; internal route navigation still needs manual validation. Production deployment dpl_9Xds9xgTdA78rxSHwa2PnBK8Z1bH requested; verify READY/canonical. Visual acceptance and actual image upload are not demonstrated by build. Principles recorded in Manga docs/author-visual-hierarchy.md. This is scoped to the author title editor; do not expand P1 business scope.


## 2026-12-09 · Manga UI/UX breadth-first sequence, levels 0–1
- User explicitly requested breadth-first review of all Manga roles, high-level first: affordance/signifiers, workflow prerequisites, visual hierarchy and visual weight. Fixed scope and sequence in Manga docs/ui-breadth-first.md: 0 entry, 1 role shells/navigation, 2 main workspaces, 3 business workflows/handoffs, 4 details/forms, 5 authenticated acceptance. Prior Author studio remains; no further deep-screen redesign until level 2 across all four roles.
- Manga commit 1cd2a1f70da676e74782154132646fa686d1edff: public registration role cards explain existing role paths; publisher invitation and qualification policy preserved; author/publisher navigation state aware, completed onboarding under account menu, supplier financial history still reachable; Reader Browse/Library/Orders with contextual history/support; admin seven task groups split Finance from Intelligence, move qualification to Suppliers, preserve 29 exact destinations and improve active path handling, account menu and responsive navigation. Added route model tests. No DB or business permission changes. Previous author content studio deployment 69720ac verified READY on canonical domain; new production deployment dpl_9BS5LqiGPHUbvCkmFVZpR8L81wAJ requested, verify canonical readiness. Level 0–1 source implementation not equivalent to authenticated visual acceptance. Next level 2 broad pass: all four roles’ main workspaces, not another isolated author form.


## 2026-12-09 · Manual QA: supplier Publishing/Finance consistency and image upload repair
- User screenshots exposed black inputs on light surfaces, inconsistent accent colors, all quotation fields exposed at once, unhelpful finance empty states, and draft image save failure. Manga commit 5cbfeb67ab2ebd8b85af8d5ee78b624e3ec56869 unifies commercial and supplier finance appearance, provides quotation index then selected-title form, readable month labels, clear empty states and relevant next actions across quotes/contracts/statements/payouts/settlements. No changes to commercial approval/settlement rules.
- Definite image defect: prior author_draft_page constraint and author_draft_save RPC regex used two backslashes before the extension; exact valid UUID WebP path returned false. Production migration 20261209032125_fix_author_draft_image_path_validation changes only literal dot expression to [.] in both locations. Rollback tests: valid path accepted by constraint; cross-title path rejected; save denied when actual storage object missing. Existing ownership, qualification, current-revision, storage existence and checksum checks retained. Actual browser upload not yet verified.
- Content studio adds explicit source selection: manga image; light novel write/paste or UTF-8 TXT import. Client image preparation up to 15 MB with local bounded WebP optimization to 768 KiB when necessary; preview and actual save required; distinct file/size/decoding/storage/validation/uncertain-save feedback. PDF and EPUB explicitly unavailable; full ordered-document import and review require a separate genuine ingestion implementation (local npm registry DNS unavailable, no unverified dependencies). Do not claim full format support. Production deployment dpl_4TUvZERfdPMf3aB6yQbDYh4Sv1ex requested, confirm live alias before signoff. This is targeted repair of manual-QA defects; breadth-first level 2 remains open across all roles. Documented in Manga docs/ui-breadth-first.md.


## 2026-12-09 · Manga breadth-first level 2 main-workspace pass
- User flagged Publishing rights and Delivery & release as still poor, explicitly asked to continue current scope. Recorded these for level 3/4 workflow/detail audit; did not revisit deep author screens.
- Manga commit b86bd226bf58b3037ad0afad76d0e67d2b0e7cf0 introduces shared Ink heading/action/empty-state hierarchy and role-specific main workspaces. Reader Browse prioritizes search and commercial volumes, moves saved items/activity to Library, preserves chapter/sample browsing and search history; Library first-chapter entry and expandable chapters; order cards emphasize price/status, preserve payment recovery and support. Supplier overview and title index prioritize actual title work, filters, verified create action and conversation. Admin overview highlights nonzero attention queues before operational groups and reference links; title-submission index has explicit review action, published catalog heading aligned. No schema/permission changes or invented covers/resume state. Existing Publishing/Finance fixes preserved.
- Production deployment dpl_6CaPhMGxUgaLGKAKeBdPFFn2dgfV requested; verify canonical readiness before signoff. Level 2 broad pass across all four roles; additional admin section indexes still need review before declaring level 2 fully accepted. Authenticated browser QA outstanding. Next scope: remaining major workspace indexes; only then level 3 recurring workflows, including flagged rights and delivery/release. See Manga docs/ui-breadth-first.md.


## 2026-12-09 · Manual QA: inline saved title revision comparison
- User requested an immediately testable expandable comparison rather than navigating to historical title pages. Manga commit b1cbc6b6a0fc79dbdf79464bece86ff850339469 adds collapsed history, descending timeline, one open revision at a time, lazy owner-checked reads through supplier_work_read, changed-field previous/current comparison, and inline read-only full historical metadata. Comparison pins the displayed head and checks for stale head at load; unknown/missing fields distinguished; JSON object key order ignored and ordered credit lists retained. Historical header distinguishes an older view. Three pure comparison tests added to existing build suite. Applies to Author/Publisher title workspace only; no schema, data, permission or publishing changes. Manuscript contents and approvals are not represented as revision backups; no restoration action. Production deployment dpl_8ewg6JfZVCEoTkC5XJPfQ8Fe9S4V requested; verify canonical readiness. Authenticated visual acceptance outstanding. Resume breadth-first level 2 afterward; rights and release screen feedback remains queued for levels 3–4.


## 2026-12-09 · Supplier Overview revision
- User elected to keep Overview, but found its standalone Add a title action visually disconnected. Manga commit 44d0f41148d8243550d1ba3be7f342e9ebdb2f2c moves a quieter outlined New title action into My titles and aligns welcome heading, title summary and activity cards in one centered responsive column. Existing verified qualification gate, counts, activity, destinations and main My titles creation button are unchanged. Shared Author/Publisher overview only. Production deployment dpl_2Ms4sqdvso5RZU6X92BNCBuPKr3T requested; authenticated visual testing remains outstanding. No scope expansion or schema changes.


## 2026-12-09 · My titles lifecycle revision
- User approved contextual title list refinement after discussing purpose of My titles. Manga commit 8ce1c6bd12a110cb5f80ff018f3ed65c7b093417, migration 20261209040938_manga_owner_title_lifecycle_index. New bounded authenticated read-only RPC uses auth.uid and supplier role, reads actual revision feedback, digital delivery/release status, print quotation/contract and published edition bindings. Owner/foreign access assertions passed; existing four author1 records show two drafts and two submissions with no delivery plan or published edition. No write or approval privileges added.
- My titles retains layout and prominent Add a title, uses All titles/Drafts/In progress/Published, meaningful row statuses and next-action links. Published includes prior released editions even when a new draft exists; distinguishes release record from active availability. Legacy Overview Submitted link preserves all submissions. Unknown data marked unavailable; page-scoped filters, no Archive without real business state. Four automated lifecycle tests added. Deployment dpl_FFBUfCVNFZobYoT2VAp1GdS2wbyZ requested; canonical readiness and authenticated browser QA to verify. No redesign of deep title management or unsupported cover/performance features. See docs/ui-breadth-first.md.


## 2026-12-09 · Author document import
- Manga commits 72b5b9af839db4771b25f2f134eb71d384d6aab5 and d15719b6f944a59677bbfaa06fb7eaa0ff7a9510 implement private local conversion and explicit preview/append of PDF images or text, EPUB reading-order text, CBZ/ZIP images, multiple images and UTF-8 TXT. No new publishing permissions or database changes. Existing owner-checked page saves remain the authority boundary. Limits 40 MB source and 100 imported pages per operation. No automatic chapter mapping, OCR, DRM handling, EPUB styling/image preservation, or native document reading. First build failed on obsolete PDF.js isEvalSupported option; removed for version 6.5.438, corrected import destination stability and added deflate bounds test. Production deployment dpl_FZYa7WszMV4V7cVMHxq9x6M4Twbj requested; confirm live alias. Browser import acceptance remains unverified. Detailed scope in Manga docs/ui-breadth-first.md.


## 2026-12-09 · MangaLight publishing agreement and BPO
- User authorized further licensing realism and UX/BPO refinement. Added title/version-specific standard digital publishing offers, explicit supplier acceptance or requested changes and immutable negotiation history. Normal delivery-plan release approval enforces matching latest accepted price, tax, sale dates and agreement reference. No changes to existing purchases/published editions, legacy manually staged path, printed procurement or staff roles. Installed migration 20261209141914_digital_publishing_mutual_agreement.sql; source and docs in MangaLight commit cbb6a5a9274dd6324442b25aedfe2cfecda79be7.
- Admin final review reuses accepted terms; single complete contiguous manuscript volume prefills chapter page counts. Shared agreement component shows terms, role-specific actions, historical proposals, status and explicit consent. Preserved independent editorial, rights and finance checks. Classroom in-app acceptance is not professional legal validation.
- Rollback test passed: proposal, correction, revised offer, other-supplier read/accept denied, stale offer denied, repeated acceptance, missing/mismatched terms rejected, exact final approval and two-version history. Post-test confirmed zero persisted agreement rows, one unchanged published approval, no active temporary delegations, anon/authenticated denied direct table SELECT; anon denied RPC. Advisor private-table RLS no-policy notice is intentional; authorized RPCs remain the access route.
- Production READY canonical https://mangalightnovel-da1l.vercel.app deployment dpl_9AriqnejVNGQBYCsBubeumrZC5u7 exact commit cbb6a5a9274dd6324442b25aedfe2cfecda79be7. Build passed; fresh authenticated browser acceptance, actual supplier agreement records, legal wording/versioning, and distinct print/legacy workflow review remain unverified. No actual legal agreement, real payment or data seeded.


## 2026-12-10 · Reader Browse — title-first workflow
- User requested a What/Why/Puksaan audit of the signed-in Reader storefront screenshot and implementation. Replaced the volume-first and duplicate purchased-chapter shelves with canonical work-level discovery, title detail, and available edition/read actions. Kept existing Browse/Library/Orders navigation; removed redundant Library header action; recent search disclosure only appears with actual history. Story type and format filters, search/reset/pagination, ownership signals, saving at edition/chapter level and accessible focus/mobile styling. Saved items remain browser-local in Library. Existing authorized school samples retained with compatible filters.
- Added service-role-only reader_bookstore RPC, migration 20261210004456_reader_title_first_bookstore.sql; existing book_sales.ready and current-sale conditions, canonical work ID, reader role checks and actual reader_page access reused. Verified two title records, Tide Clock as owned for an eligible reader and unowned for another, accessible chapter link only for owner, print/digital/type/search filters, empty and missing-title results, nonreader denied, anon/authenticated RPC execution denied. No new books, funds, orders, accounts or reading entitlements. Existing checkout and Library routes unchanged.
- Genuine cover, synopsis and public creator data not available in the current approved catalog. Typographic jackets are intentional placeholders, not artwork or invented metadata. Browser acceptance of revised desktop/mobile interface and actual click-through to existing checkout/read/save still outstanding. Build compiled and 61 BI/general regression tests passed. Vercel production canonical https://mangalightnovel-da1l.vercel.app READY at f861d892448bd9cf80bb5986a43000f2ea6dc3cd (dpl_CA1B1VJ5RVoQs3K4fbRCPxPdYLCS). Details in MangaLight docs/reader-bookstore.md.


## 2026-12-10 · Reader Library — What/Why/Puksaan
- Reviewed four screenshots and current source. Removed redundant Browse CTA, purchase-record style nested cards, owned-chapter save buttons, and reading/order activity block from Library. Dedicated My books and Saved views, immediate reading-status filters, canonical title/volume card, chapter statuses, accessible direct reading actions, responsive layouts and placeholders consistent with Browse. Saved records preserved browser-locally.
- Added reader_library_workspace via migration 20261210005728_reader_library_progress_workspace.sql, service-role-only active-reader gate, existing ownership, reader_page and retained reader_resume checks. Verified an actual checkpoint holder has Tide Clock 1/2 completed (Chapter 1 completed, Chapter 2 unstarted), another owner 0/2, unowned reader empty, staff denied and anon/authenticated direct execution denied. No simulated progress or data mutation. Library continuation chooses latest started unfinished accessible chapter or next unread; one-click route auto-opens existing reader without bypassing access checks. Existing checkout/entitlements unchanged. Security advisors no finding specific to new RPC.
- Production READY canonical https://mangalightnovel-da1l.vercel.app at 4033a5a7e672ed6b0431639da08a3d407d0e93b5 (dpl_FVzVc4BMAP6yCt1dXUw14dVZVUkt); build and 66 general/BI regression tests passed. New four tests cover next chapter, unfinished, completed and inaccessible selection. Authenticated browser/viewport and auto-open click-through not performed. Actual artwork/public creator metadata and cross-device saved sync remain unavailable; no new content or role. See docs/reader-library.md.


## 2026-12-10 · Reader information architecture — Library versus Wishlist
- User approved removing redundant My books/Saved tabs and moving purchase-interest saves to Browse. Library now opens directly to owned books, chapter status and continuation, with existing reading filters preserved. Browse and title details provide secondary Wishlist link; unowned paid digital and print editions have explicit Add to wishlist control; no new save controls on owned digital editions or free chapters. Old Library Saved URL redirects to Browse Wishlist. Existing browser-local saves preserved; legacy chapters displayed separately only if present. Responsive wishlist rows and touch targets. No new database, role, purchase, or account sync. Existing saved book records may remain after purchase until removed. Source 159757bb43c9781561ad872220d4749c3fbb7734, production deployment requested dpl_Cxuhms5PZe5bEehAzMqThBmj1hY9; browser acceptance not performed. See docs/reader-library.md.


## 2026-12-10 · Wishlist also visible in Library
- User preferred wishlist items in My library too. Reused shared Wishlist component inline below owned books, with distinct heading/count, compact empty state, and no redundant tabs. Browse remains a second entry point to the same browser-local account store; legacy chapter saves remain separately labeled. Reading filters remain scoped to owned books. Old Saved URL redirects to Library wishlist anchor. No storage duplication or permission changes. MangaLight source 6d96b323a56c806aabee5386cdf0425f5aa55164; production deployment requested dpl_EjTA5y8hVuTxUBjFeWQM4TZNk6nN. Browser acceptance pending.


## 2026-12-10 · Headquarters Technical Admin — What/Why revision
- Compared the provided Technical overview screenshot with the production-connected source. Put actionable staff changes, department permission requests and synchronization exceptions ahead of passive assignment counts. Each queue uses its existing role-checked RPC; only pending records with can_act are counted for the signed-in technical administrator. Unavailable data is not presented as zero.
- Consolidated assignment analytics beneath Staff access, preserving its route, role checks, and independent OLAP report. Staff directory now filters immediately by email, role and verification, with URL-backed filters, count, clear action and a locally scrolling table. Existing staff/permission authorization and application procedures are unchanged.
- Clarified that synchronization snapshots and configured jobs do not establish overall availability or successful job execution. Added localized skeletons for overview, staff directory and system status. No fabricated incident, uptime, execution, or audit data; no new account role, migration, or business authority. Source changes through b6f8701b17abc37df5e970ceca7cddb3bdc74603. Build, production-domain and signed-in visual acceptance must be verified separately. Remaining work: actual job execution evidence, incident recovery and end-to-end access workflows, detailed Executive review and browser/mobile validation.


## 2026-12-10 · HQ role workspace consolidation
- Implemented task-oriented Executive navigation (Overview, Performance, Decisions, Organization) and Technical Admin (Overview, Access, Systems, Activity). Existing report and decision routes retain server authorization. Legacy Departments redirects to Performance. Performance defaults to latest closed-month measures and report directory, department scope preserved in URL, advanced analysis collapsed per series, coverage and export available. No incompatible cross-department totals or invented metrics.
- Executive overview prioritizes reviewable opportunities, authorized disclosure queue and Owner-only financial decisions, with confirmed feasibility follow-up and department report links. Decision category tabs, exact evidence summary and existing outcomes/authority guards retained. Organization and Access share role-specific navigation; actionable staff and permission requests sort ahead of historical entries; permission requests precede directory.
- Technical Systems filters existing synchronization records by status and dataset and refreshes with router.refresh. Activity combines existing authorized staff/permission request records; not a full audit log. Added responsive cards and localized loading for key executive and technical routes. No schema or role changes, no new financial grants, no fictional job history, service health or incident actions.
- Remaining: true job execution monitoring and incident/recovery workflow, fuller technical audit evidence, comparable company financial rollups, real signed-in and responsive browser acceptance. Build/domain verification separate.


## 2026-12-10 · Single active Library view and company-wide UX standard
- User clarified Wishlist belongs in the existing reading-status selector, not stacked below the owned shelf. Library now selects one view via URL; Wishlist and owned content are mutually exclusive, count uses existing browser-local store, legacy saved chapters have a conditional separate view only when needed. No duplicate saves or entitlement changes. Production READY canonical MangaLight at 76eb9e9dcd99af4b62b601de774235b4874c4782 (dpl_7ubGWdm2qAwnb4c6LZiY6QoD7C9U); build passed. Actual signed-in interactions and viewport acceptance not performed.
- Recorded UI-UX-003 in shared architecture/ui-ux-release-standard.md and all four AGENTS.md files: one active task view, no stacked unrelated content or redundant selectors, task-related scrolling only, immediate selection, responsive reflow and accurate localized loading. This is a company-wide implementation standard, not a claim that all existing screens were retrofitted. HQ/Anime/Merch changes are documentation only.


## 2026-12-10 · HQ screenshot grilling and wholewide bounded workspace standard
- UI-UX-004 added to shared release standard and department AGENTS files for MangaLight, Anime and Merch. One task, local desktop record scrolling, fixed controls, one selected record, no unrelated stacked views; mobile list-to-detail and normal reflow.
- HQ Systems separates synchronization from scheduled configuration; report publication remains a separate guarded route. Overview omits zero-valued attention links and redundant access-history panel. Staff and permission change views separate pending work/history/current directory/authorization; exact selected record with local list/detail scrolling and mobile list-to-detail. Activity links to exact request and prevents arbitrary status/date breaks. Staff directory bounded; assignment analytics visually aligned with HQ while retaining OLAP. No change to database, role or financial authority. Signed-in browser and viewport verification outstanding; other departments' pages not yet re-audited under UI-UX-004.


## Preserved parallel main-branch diary entries (historical)

## 2026-12-02 · Second branch role-focused redesign (HQ and Manga only)

- Reinstated HQ staff and executive workspaces with separate role-scoped navigation, and Manga editorial administration with Publishing, Accounts and Intelligence. Existing pages and authorization preserved; both initial preview builds reached READY. No production promotion or database mutation.
- Reused authorized department and local OLAP reports and added a six-closed-month evidence gate, descriptive monthly values, diagnostic period comparison, trailing-three-month baseline with rolling error, and rule-based advisory review guidance. No generated commercial facts or automatic decisions.
- Manga now has a read-only published-book catalog, restored submissions, release, print fulfillment, invitation and conversation screens. Staff provisioning, print publication, finance settlement, complete digital sales reporting and other operator-only workflows are not claimed complete. Other account workspaces remain in reset state on second. Added evidence-gate unit tests; no live signed-in test recorded here.

## 2026-12-02 · Production release of admin redesign

- Released the HQ and Manga administration redesign only, using selected presentation and analytics changes from `second` on top of `main`. The Manga customer and supplier interfaces, invitation flow, recovery and guest catalog remain the existing working production versions. Anime and Merchandise were excluded. No database migration, role change or payment activation is included.

## 2026-12-02 · Offer and finance release workspaces

- Added approved Manga print and chapter handoffs, clearing the staff action that used to require direct database access. Added Anime episode scheduling and withdrawal, Merch stock-backed product publication, and approved project brief assignment for producers and manufacturers.
- Added daily sales reconciliation screens for Manga and Merchandise, monthly finance review and approval in all departments, and the HQ finance publication workspace for delegated technical administrators.
- Isolated checks covered stocked offer checkout, Anime delivery rights and withdrawal, chapter and print handoffs, brief assignment and revocation, monthly and daily reconciliation, and the HQ queue and publication gates. Verified production screens without seeding approvals, clearance data or finance records. [Release workspaces](v2/release-workspaces.md)

## 2026-12-10 · Anime catalog release scenarios

- Added ten labeled QA previews backed by 32 verified private, silent black MP4s. The catalog covers older titles, recent releases, current availability, upcoming releases, and ended release windows, with two examples each. Scenario dates use Philippine time and carry no commercial or viewing entitlement.
- Verified the live catalog and search for all five statuses. The previews use their own catalog records and preserve the supplier offers, production release workflow, and viewing and finance reports. [Anime migration](https://github.com/hebratech01/anime/commit/f62c7430c4731011bb1f1f66266420de0b3cc1f9)

## 2026-12-10 · Interaction latency research

- Reviewed the four main branches. All four have a root loading screen and a shared submit button that changes its label as soon as a request starts. Anime and Merch public search already use client-side transitions. Merch dims the grid during both the typing delay and the server request.
- In Chromium spot checks, Anime and Merch public search updated the URL in about 0.6–0.7 seconds, including 300–350 ms of typing debounce. Both kept their headings and made zero new document requests. On an emulated mobile connection, Anime's Coming soon tab kept the heading, search, and tabs visible while changing the cards. Signed-in route and write timings remain unmeasured.
- Proposed a sequence for all four sites. Keep shared navigation mounted, prefetch repeat destinations selectively, preserve results during updates, and show delayed feedback only in the affected region. Keep server confirmation for payments, approvals, and access changes. Measure input-to-paint and input-to-fresh-results separately. Reference patterns include [Next.js client transitions](https://nextjs.org/docs/app/getting-started/linking-and-navigating), [React Suspense](https://react.dev/reference/react/Suspense), [Turbo Drive](https://turbo.hotwired.dev/handbook/drive#displaying-progress), and [Shopify predictive search](https://shopify.dev/docs/storefronts/themes/navigation-search/search/predictive-search).


## 2026-12-10 · Resolve Headquarters production branch divergence
Merged the advanced, previously production-verified workspace tree with the main branch history and preserved the parallel research and release-workspace notes. Main is the sole HQ release branch going forward; no direct edits to second. Legacy publication URL redirects to its guarded current workspace. No force push, database change, or new permissions. Verify production domain after merge.

## 2026-12-10 · Connected classroom catalog

- Built four linked classroom examples spanning an original MangaLight reading sample, an Anime adaptation preview, and a Merch concept. The titles are Cloudline Station, Lantern Harbor, Saltwind Atlas, and Signal Orchard.
- Verified four MangaLight supplier submissions and eight original chapters, four Merch concept submissions, and fourteen Anime preview episodes across the four matching titles. Signal Orchard adds two verified private videos. The HQ register references the verified department records, with stored source revision and verification dates.
- MangaLight and Merch samples use the existing classroom account eligibility. HQ exposes the register to executives. These records carry neither payment nor stock, commercial approval, subscriber access, or warehouse reporting evidence.


## 2026-12-10 · WholeWide read-only audit foundation
- Removed standalone technical assignment analytics; legacy route redirects to staff directory. Technical Activity becomes Audit logs, with server-filtered read-only records, exact account UUID, role at capture, resource, operation, target and safe state metadata, local scrolling and one detail. Historical access requests remain in Staff changes / Department permissions.
- Live applied capture migrations: HQ 20261210020505 (25 tables), Manga 20261210020510 (54), Anime 20261210020515 (50), Merch 20261210020520 (50). HQ 20261210020608 adds signed pull, acknowledged batches and duplicate-safe storage. Migrations recorded in source. No raw payloads, credentials, message bodies, financial amounts or IPs; private RLS tables denied to anon/authenticated. Read RPC requires confirmed Technical Admin via existing role guard; signed department RPC requires existing verification key and short expiry. No account permission changes. Actor uses auth.uid and current role at event capture; service operations without identity labeled system/unattributed. No historical reconstruction.
- Verified rollback-only actor capture on all four databases, HQ Tech read / Executive and anonymous denial, invalid department signatures rejected, all three signed polling routes successful. Three explicit diagnostic transport verification records created in the departments, not business events. Uncovered: authentication failures/sessions, denied operations and rolled-back transactions, read-only activity without persisted records, scheduled execution outcomes, retention/archival policy and complete per-workflow attribution. No claim of full activity coverage or immutable against privileged DB operators. No signed-in browser acceptance yet.
