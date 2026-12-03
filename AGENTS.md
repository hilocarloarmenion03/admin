# Loxada headquarters

- Apply the [Loxada OLAP reporting standard](loxada/olap-reporting.md) when building or changing analytical reports. Keep account actions and other operational forms separate from analysis.
- Use the [locked V1.0 business baseline](https://github.com/hilocarloarmenion03/loxadaentertainmentscompany/blob/main/knowledge/specification/v1.0.md) for business rules and report definitions.
- Apply [BI engineering](loxada/bi-engineering.md) and read the latest V2 decisions and diary before changing metric semantics.
- Work on `second` for every LOXADA change and release each completed, verified update to its existing Vercel production project. Verify the exact production commit, READY state and main domain; report blockers. Public registration links/headings use **Create account**; HQ/staff remain invitation/provisioning only.
- **UI-COPY-001** — No internal workflow exposition in user-facing UI. Keep screens task-focused: labels, inputs, actions, actual status and essential guidance. Put business rules and approval procedures in documentation or context-specific help. Preserve required disclosures, material terms, consent and actionable security/error guidance. Review visible copy before release.
- Follow [integrated architecture](loxada/architecture/README.md) for every vertical slice; trace source, exact revision, authority, history, consumer and exception before shipping. No UI-only fake actions.
- Follow [small-team authority](loxada/architecture/small-team-authority.md). Do not invent account types or duplicate staff identities for compatible functions; use scoped delegation and transaction-level separation. Preserve independent approval, Owner escalation and payment reconciliation.
