# Commercial lifecycle — implementation and launch gates
2026-12-04. Scope: Anime licensing and commissions; Merchandise wholesale, sample and bulk manufacture. Manga digital supplier statements remain separate; Manga print procurement and digital payout authorization are not covered.

## Connected local workflow
1. Current supplier application, qualification, submitted item and exact revision; invited work also requires active invitation and brief. 
2. Department admin submits the exact commitment, full related amount in integer centavos, quantity, scope, exclusivity and deadline against an independently authorized related-scope budget.
3. Distinct delegated rights and finance reviewers record evidence references; a third independent approver records authorization. A routine nonexclusive license or wholesale request is eligible for delegated approval only if the entire related budget is <= PHP 50,000; otherwise require explicitly verified Owner authority. The requester cannot approve and the reviewers cannot double as one another.
4. Transaction reserves the amount against the budget ceiling. Same item/stage cannot be recommitted at a different revision without an amendment process. Sample must be accepted before manufacturing bulk. New commitments are held if authority, offer, budget or review expires.
5. Requester records actual executed contract and notice to proceed. Recording is not signing; the supplier sees only their own executed contracts.
6. Supplier submits delivery evidence. Independent authorized acceptance reviewer records delivered/accepted quantity, verified invoice and payable. Aggregate quantity and payable cannot exceed the contract. Anime records one exact media version per delivery. Merchandise stock lots must match contract, SKU, inspection line and quantity. Anime new release clearances must match exact item/revision, executed contract and accepted media version. Existing purchases/stock not rewritten.
7. Independent authorized payment verifier records matched external payment reference, amount, confirmation time and reconciliation evidence. This does not initiate money movement. Historical contracts survive expiration of pre-contract approval.

## Configuration required before use
- Verified work identities and named, time-limited commercial_work.delegation scopes. No Owner is inferred from ordinary staff. Current Anime and Merchandise each have only two verified department admins, while the requester + rights + finance + final approver require four distinct actors. Do not give all roles to one person or invent staff.
- Owner identity and mandate must be verified separately. Local scope 'owner' is explicit trusted-operator staging of a separately verified identity; a central HQ Owner approval transport and dedicated HQ Owner authentication are NOT implemented. 
- Real Owner-approved related-group budget with ceiling, approved evidence, and expiry; trusted operator registers commercial_work.budget. Budget grouping must encompass all related expenditure. No budget or delegation seeded.
- Actual supplier qualification, current offers, contractual scope, signed documents, delivery/inspection and invoice/payment evidence. No fake records.
- The commercial ledger does not replace payments, provider reconciliation, independent rights/media QC or inventory controls. No external payment is performed. No automatic budget release after abandonment; amendments, cancellations, staged advances, partial payments, and obligation handover require further implementation.

## Acceptance evidence
Both department database migrations installed. Tests: anonymous/private grants, undelegated owner/acceptance/payment denied, verified admin queue shape, supplier budget/offer isolation, supplier request denial, unknown offer denied, unauthorized new media/lot insert rejected. No real contract/approval/payment created. Both departments had zero submitted qualified offers, zero budgets and zero commercial grants at inspection; positive contract-to-payment and authenticated browser tests are NOT verified. This is a guarded local implementation, not unrestricted commercial readiness.
