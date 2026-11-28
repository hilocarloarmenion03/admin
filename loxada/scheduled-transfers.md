# Scheduled department transfers

HQ polls approved Manga title engagement months, Anime title viewing months and Merchandise inventory days. A private PostgreSQL cron job runs the queue every minute. Each source checks its own active exact-packet approval and returns the approved aggregate only when a signed HQ request names its project, dataset, period, revision, permission, digest and expiry.

## Registering a real transfer

1. The department Steward reviews the exact canonical JSONB packet, reconciliation and disclosure evidence. Record the approved SHA-256 digest in the source release register for the period and revision. For Manga this is manga_analytics.transfer_release. Anime uses the approved viewing release and Merchandise uses the inventory release approval.
2. The trusted HQ operator independently registers the same digest and the verified decision, purpose, reconciliation, disclosure and validity evidence in hq_warehouse.export_permission. In the same transaction insert its permission_id, dataset, period and revision into hq_warehouse.transfer_queue. The queue accepts each permission once. Future approvals wait for their effective time.
3. Inspect state, attempts, requested_at, next_attempt and outcome in the private queue. Network failures and unavailable source packets retry with a bounded backoff through permission expiry. A rejected or conflicted intake is held. Review the source decision and intake audit before requeuing a corrected, authorized revision. A staged row has passed HQ validation. Publication remains a separate authorized decision. Withdraw a revoked source packet and its paired HQ permission.
4. Publish the approved revision through the dataset's HQ publication function after revalidating source authority. Subsequent use requires current audience approvals. No queue activity is necessary when there are no authorized transfers.

## Hosting and credentials

HQ uses pg_cron, pg_net, Supabase Vault and pgsodium. Sources use pgsodium. Only the department public API key is needed for HTTP routing. The HQ operator calls configure_transfer_route with the supported dataset, verified department project ref and its publishable API key. HQ creates a separate Ed25519 signing key per route inside the database and stores the secret in Vault. Install only the returned public key and corresponding source project ref in the department's private department_transport.hq_verifier table. The department function grants anon only the ability to present an expiring signed request. Revoke its verification key before rotating a compromised HQ signing key. Never copy Vault secrets between projects. On a restored database, recheck routes, verifier keys, permissions, held jobs and cron activation before resuming work.

The three production routes and verifier keys were provisioned. Transport uses HTTPS to the fixed Supabase project host. Jobs store status and permission identifiers. Source packets are transient in pg_net responses and removed when consumed. HQ staging holds accepted records under the relevant warehouse retention rules.
