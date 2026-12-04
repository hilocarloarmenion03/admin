# LOXADA isolated demonstration — Harbor Tales

Status: source scenario SQL tested in rollback; 18 exact source-calculated finance packets successfully staged/published/reconciled in an HQ rollback fixture. Persistent demo loader implemented but not run in a real isolated environment. The final stored pre-provisioned identity-mapping regression call was blocked, so actual password sign-in and the final reusable HQ loader are unverified. Do not claim deployed accounts or actual revenue.

## What the scenarios contain
- Manga: reader and second reader, creator, two existing-role admin actors, 15 historical reader accounts; purchased and pending order, duplicate refund, support threads, qualified supply submission, three supplier/admin messages; six volumes and 75 historical purchases. Same supplier UUID is referenced by sale terms. Catalog lacks actual authored chapter assets; digital access support is deliberately represented, not a real reading session.
- Anime: subscriber, licensor, two admin actors, 15 historical subscribers; active plan, queued unused plan, duplicate and confirmed future-period refund, qualified licensor submission and three messages; 75 historical paid periods. No licensed video or independently attested watch events.
- Merchandise: buyer, wholesaler, two admin actors, 15 historical buyers; supplier qualification and contracted lot (120 accepted units), three messages, paid order, dispatch/delivery, inspected return, exact approved refund, plus 75 historical delivered orders at original item price 1000 centavos and lot unit cost 500 centavos. Restock is not inferred. Product catalog assets and real shipping are not provided.
- HQ: executive and technical admin, independently scoped demo audiences; import of six months each of Manga book sales, Anime subscriptions and Merch sales. Three other report types remain unavailable until their true source workflows are added. No fabricated engagement, watch seconds or stock snapshot packets.

There are 60 planned login identities across four independently authenticated projects. 225 historical purchases/paid periods are generated from simulated customer accounts, 10–15 distinct contributors per closed month. Existing source candidate functions compute the packets, including daily close checks in Manga and Merch and privacy suppression; no seeded dashboard aggregates. The rollback-only tests ran against the current production schema and retained no fake records. On 2026-12-05 the six months were June–November 2026; the script uses the most recent six closed Manila months and should be reverified for other calendar windows. Synthetic history is imported at setup time, not real historical registration or legal/payment evidence. All labels/evidence refer to demo; no external transfers, rights contracts or carrier calls.

## Separate environment is mandatory
Do not run the persistent seed on any of the four existing live projects or merge demo data back. Use four empty local Supabase instances or four dedicated hosted branches/projects with matching schema/migrations. No production secrets, real provider keys, SMTP, signing keys or cross-project endpoints. Disable cloned cron jobs and any external integrations first. Use distinct local ports when using localhost. Confirm the schema exists and is complete; branch migrations may need reconciliation. Preview frontend deployments should point only to the corresponding demo database and use an obvious DEMO environment label; do not change production environment variables or aliases. Branch setup may incur charges. Current connected accounts had no existing development branches; creation returned a cost-confirmation requirement. Quoted USD 0.01344/hour per branch; four = USD 0.05376/hour (USD 1.29024/day, about USD 38.71/30 days), before other usage. No branch was created.

## Seed workflow (operator, isolated database only)
The shared Node 22+ script uses psql and the Auth Admin API; credentials supplied via local environment, not committed. It rejects all four known live project references, mismatched API/DB host, nonempty user/operational records, and active cron jobs. It provisions unique random passwords via the isolated Auth API, verifies password login, binds SQL fixture rows to exact confirmed demo IDs, and writes credentials privately (0600) outside the repo. No password is checked into source. It refuses automatic deletion/reset of nonempty targets. Keep the private output directory secure; remove after handoff. If seed fails after any account creation, inspect the isolated environment and credentials file instead of rerunning or deleting live records. Source script defaults to rollback; only the guarded loader changes final transaction into commit. Never manually change rollback to commit in a live database.

For each isolated source, set:
```sh
export DEMO_CONFIRM_ISOLATED=YES
export DEMO_PROJECT_REF=local # or dedicated branch project ref
export DEMO_SUPABASE_URL=... # isolated API URL
export DEMO_DATABASE_URL=... # matching direct PostgreSQL URL
export DEMO_SERVICE_ROLE_KEY=... # isolated admin key
export DEMO_ANON_KEY=... # isolated anon key
node loxada/demo/seed.mjs manga /path/to/mangalightnovel
# Change environment to the independent Anime instance:
node loxada/demo/seed.mjs anime /path/to/anime
# Change environment to the independent Merch instance:
node loxada/demo/seed.mjs merch /path/to/merch
```
Each prints a private output directory with account credentials and the six source-derived finance packets. Change all environment settings to the independent HQ database and run:
```sh
node loxada/demo/seed.mjs hq /path/to/admin /path/to/manga-finance-packets.json /path/to/anime-finance-packets.json /path/to/merch-finance-packets.json
```
HQ validates exact periods and dataset scope, uses original digest/permission/stage/publish functions, and compares facts to the supplied packets. Permissions valid for 30 days in the simulation. These are demo approvals only. Do not connect the live automatic exchange.

## Acceptance still required
Provision the isolated databases, execute the guarded loader, verify real Auth sign-ins, role-specific browser screens, ownership, conversations/unread state, customer orders and supplier settlement records, HQ reports/forecast/UI at mobile and desktop, and nonempty signed demo-to-demo transfer. Add remaining supplier roles, readable original content, playable original media, inventory snapshot and reading/viewing source coverage. Preserve all live credentials and business records. Existing BI/UI and exceptional financial work remain in the main tracker.
