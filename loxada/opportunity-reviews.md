# Department opportunity handoff

A Manga department can propose investigating an Anime adaptation. An Anime department can propose investigating a Merchandise product category. HQ records a feasibility decision for the specific revision received. The source department owns its evidence. [Central workflow contracts](https://github.com/hilocarloarmenion03/loxadaentertainmentscompany/blob/main/knowledge/specification/v1.0.md#L5791)

## Prepare a proposal

1. Identify the work or title in its source department. Record the source case UUID and positive revision. Use the same case UUID across corrections.
2. Select a period with verified departmental evidence. Record its inclusive start and end dates and the exact evidence UUID and revision. Verify the source report's population, measure definition, reporting cutoff and reconciliation.
3. Have an authorized operator confirm the independent release approval covers this exact revision, purpose, recipient, permitted fields and disclosure risk. Retain that approval UUID. The HQ table stores references, so the submitting operator must verify them against the actual source records.
4. Write the reason to investigate and the outstanding rights question. For Anime to Merchandise, include the proposed product category. Use only information the approval permits. Keep identifiable readers, viewers, supplier contacts, contracts and protected source material in the originating department.

## Deliver to HQ and record the decision

Trusted intake writes the validated proposal to the private HQ table. The current implementation requires an authorized database operator or integration with explicit insert privilege. There is no public submission RPC. The receiving table requires the following fields. [HQ migration](../supabase/migrations/20261126040000_opportunity_review.sql)

| Fields | Accepted values |
| --- | --- |
| path, source_case, revision | manga_to_anime or anime_to_merch, UUID, positive integer |
| subject_ref, period_start, period_end | 1–160 characters, two dates in chronological order |
| evidence_ref, evidence_revision, approval_ref | UUID, positive integer, UUID |
| rationale, rights_inquiry | 1–500 and 1–240 characters respectively |
| product_category | 1–80 characters for Anime to Merch. Use SQL NULL for Manga to Anime. |

Use parameter binding. After an ambiguous write, look up the unique path, source case and revision. An identical stored row confirms receipt. Investigate conflicting content and send a separately approved newer revision when a correction is due. Preserve the original row and its decision.

A confirmed HQ executive opens **Feasibility reviews**, selects **Approve investigation**, **Return for information**, or **Decline**, and records a reason of 1–240 characters. The screen shows the latest revision of each case. HQ stores one decision per revision. A later revision requires a new review. Route the recorded outcome to the receiving department under its own authority and record its receipt locally. Rights clearance and investment authorization have independent evidence. [Executive review page](../app/executive/opportunities/page.tsx)

## Relationship to warehouse reporting

The Manga engagement staging script moves an approved monthly aggregate batch into HQ staging. It requires separate configured database services and an active exact-digest permission. Publication has a separate review. A feasibility proposal has its own purpose, references and release approval. Staging an aggregate does not create a proposal or issue a decision. [Transfer script](../scripts/stage-manga-engagement.py) · [Reporting map](reporting-data-map.md)

## Verification as of 27 November 2026

The HQ release verification recorded zero production proposals and denied anonymous access. Code review confirms the current-revision filter, a confirmed executive role check, and a unique decision per proposal. Verification with a real approved source case still requires an eligible proposal, an actual executive decision and a receiving department receipt. The current HQ screen covers intake review and decision recording. [HQ implementation](https://github.com/hilocarloarmenion03/admin/pull/13)

## Slice 2 operator procedure
Use Manga/Anime admin Opportunities to submit the case against locally approved engagement evidence. An independent trusted operator verifies requester/reviewer separation, privacy, rights inquiry, purpose, exact revision and recipient before `department_cases.approve_case(case_id, approval_uuid, reviewer_ref, review_ref, expiry)` (max seven days). Obtain `department_cases.export_case(case_id)` and relay unchanged to `hq_opportunities.intake_case(packet)` in HQ; the latter requires the same current published engagement batch digest and subject. Only a current authorized executive with the relevant report audience can review; investigation requires valid case binding. After an investigate decision, export `hq_opportunities.export_investigation(hq_case)` and relay unchanged to Anime or Merch `department_cases.import_investigation(packet)`. Department admins acknowledge and record actual feasibility findings. Trusted operator relays `department_cases.export_receipt(hq_case)` to `hq_opportunities.import_receipt(packet)`; both exact replay and conflicting payload behavior are checked. Recheck source approval/revocation before review and delivery; mark HQ case_binding.revoked_at on a verified revocation. No transfer of raw customer data or spending approval. Return/decline feedback, multi-revision corrections and automated signed transport remain outstanding. Never invent evidence or approval references.


## Slice 3A — signed source intake and feedback
HQ's cron worker polls Manga/Anime every minute using the existing fixed project route, Vault Ed25519 key and a separate loxada-case-exchange-v1 signature over target, action, canonical JSONB digest and short expiry. Pages contain at most 20 independently approved cases; keyset cursor rotates and retry retains cursor/feedback. An active packet still must match exact HQ publication and pass the existing intake function. A null packet marks an already received case's source evidence unavailable. All case approval/export requires a fresh active observation (<10 min), and HQ approval/digest rules still apply. Missing published evidence is held and checked again. Source receives verified HQ receipt timestamp and recorded outcome, not reason or raw identities. No false delivery claim. With large backlogs, freshness may expire safely; increase capacity only after testing. No automatic receiving-department delivery or findings relay in this slice; independent review of free-text disclosure, receiver revocation handling and full revision protocol remain necessary. pgsodium is existing infrastructure but pending deprecation upstream; plan a separate reviewed migration of signing technology.

## Slice 3B — signed investigation delivery and reviewed findings
HQ operator records independent disclosure approval for exact decision packet via hq_opportunities.approve_decision_release(case_id, reviewer_ref, review_ref, expiry), after reviewing authority and free-text content; expiry max seven days. HQ worker scans reviewed decisions, uses existing fixed Anime/Merch route and separate Ed25519 signature domain, sends current exact packet or pause, and accepts matching delivery observations and acknowledgment. Receiver requires a fresh lease max five minutes for new actions, blocks expired/paused cases and ignores older lease updates. Findings remain local until independently reviewed by trusted Steward (department_cases.approve_findings), then exact receipt returned automatically. HQ hides findings content if disclosure is no longer confirmed within ten minutes; historical receipt retained. Local confirmation is based on digest of imported result. No automatic business approval or spend authority. Reviewed approval remains operator-mediated; renewals/revisions require separately designed authorized procedure. Positive workflow, revocation latency under load and signed-in UI still require acceptance testing. No real data fabricated.
