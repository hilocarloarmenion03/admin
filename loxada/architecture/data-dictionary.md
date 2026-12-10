# Logical data dictionary
Logical names are contracts, not assertions of physical tables. Adapt to existing schema; no parallel tables for the same source of truth.
| Entity | Owner / stable key | Required relationships |
|---|---|---|
| Account / role assignment | department + local user UUID / assignment ID | verified identity, role, authority, effective dates |
| Supplier relationship / application | dept + relationship ID / application ID + revision | supplier type, applicant, invitation where required, reviewer, evidence |
| Work / volume / episode / SKU | dept + catalog ID | credits, version, format, rights/offer |
| IP mapping | HQ approved mapping ID | source and target local entity IDs, effective dates, review; not rights |
| Offer version | local offer ID + revision | exact price/tax/currency, rights, supplier, validity |
| Order line / purchase | local ID | actor, offer snapshot, quantity, expected charge |
| Charge / refund | provider namespace + external ID | purchase, amount, currency, verified time, evidence; refund links charge |
| Paid period / entitlement | local ID | original matched purchase, rights, service boundaries |
| Stock lot / movement | location + lot ID / event ID | original accepted unit cost, SKU, PO, quantity, custody |
| Delivery / return | shipment + line + event ID | original order line, lot, accepted quantity, verified evidence |
| Contract / commitment / milestone | local ID + revision | supplier, exact scope, approval, amount, acceptance |
| Event | source namespace + event ID | record ID/revision, actor, times, correlation, evidence, correction |
| Report | dataset + partition + revision | definition version, digest, coverage, cutoff, approval, reconciliation |
| HQ case | path + source case UUID + revision | evidence ID/revision, approval, requested action, decision and downstream acknowledgment |
Money in integer PHP centavos, quantities integer, dates UTC instants with named Manila business-day basis. Preserve historical terms. No cross-department customer identity merge.
