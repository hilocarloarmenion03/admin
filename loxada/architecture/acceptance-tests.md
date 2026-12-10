# Acceptance and release gates
For each slice record exact commit, database migration version, environment, actor scope, input/evidence, expected/actual result and reviewer. Synthetic tests stay outside production. Require build, focused logic tests and authenticated permission/UX checks; record blockers.
| Scenario | Expected |
|---|---|
| Exact duplicate payment/transfer | one effect; conflict rejected |
| Late/incorrect payment | original checkout linked; no unearned access; refund case |
| Last stock concurrency | one allocation; late payment recheck |
| Refund/return partial | original charge/line and cost; confirmed cash distinct |
| License expires | affected access stops, obligations routed |
| Prime Producer public signup | rejected as supplier; invitation preserved |
| Approval on changed revision | denied; new review |
| HQ feasibility | no spend; receiving receipt/outcome needed |
| Owner-required commitment | blocked without exact Owner decision |
| Report candidate missing/expired/revoked | not approved; no false zero |
| Transfer failure/correction | retain prior still-authorized revision, no silent replacement |
| Snapshot/ratio/distinct | final period, weighted recomputation, no unsupported distinct rollup |
| Small cohort | no disclosure by totals or subtraction |
| Tech admin opens executive report | denied in backend |
| Staff revoked | access denied, cases reassigned |
| History absent | no fictitious event/time |
| 320/768/1440 and keyboard | core workflows reachable, concise copy |
Use existing test suites and BI skill synthetic examples. Test source release vs HQ publication separately. Production-ready build alone is not signed-in business validation.
