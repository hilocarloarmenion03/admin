# Business workflow contracts
Each stage is local and authorized. State changes are atomic with audit/event records and durable integration intent where needed. Do not generate fictitious transitions for old records.
| Process | Input -> action -> output | Next owner / failure |
|---|---|---|
| Identity | verified login or invitation -> application revision -> qualification | supplier workspace; return specific missing field, preserve customer access |
| Manga supply | title/edition/files + rights + terms -> review -> exact approved offer | reader purchase; change requires review |
| Anime licensing | rights dates/territory/media + terms -> review -> release | eligible subscriber; expiry stops play, remedy existing obligations |
| Anime commission | approved feasibility/brief -> invited qualified quote -> Owner commitment -> milestones | accepted delivery to Finance and catalog; disputed part held |
| Merch sourcing | quote/PO or sample + separate bulk authority -> received lot and inspection | sellable stock; reject/quarantine nonconforming goods |
| Customer purchase | exact offer/price/quantity -> confirmed matched charge -> access/hold allocation | entitlement/dispatch; duplicate/late unfulfillable charge refund case |
| Physical delivery | paid allocation + dispatch -> verified line delivery -> sale and original cost | Finance; partial delivery and return separate |
| Refund | remedy -> authority + finance review -> provider confirmation | cash refund and earned credit independent; no duplicate |
| Settlement | accepted work/delivery or earned digital share -> reconcile -> statement -> cash confirmation | supplier; disputed/unverified amount held |
| Close | source ledger + independent control total -> reconcile -> exact digest release | HQ validates/publishes or rejects; corrected higher revision |
| Opportunity | approved evidence + rights inquiry + request -> HQ feasibility -> receiving acknowledgment/result | separate commitment decision; retries preserve case/revision |
| Staff lifecycle | authorized assignment -> provisioning -> verify access -> revoke/reassign | independent technical audit; pending work survives departure |
Use detailed V2 operating rules; 15-minute stock hold, PHP 200/30-day prepaid, 80/20 digital terms, no ads. Cases have responsible owner and outstanding obligation; never infer completion from message delivery.
