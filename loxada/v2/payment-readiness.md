# Loxada V2.0 · Payment and release readiness

The three departments use a gated PayMongo hosted-checkout adapter. At the environment review, no PayMongo or carrier configuration was present in the production commerce projects. The payment button requires a configured live provider and an explicit enable setting. [Business rules](decisions.md) · [Launch checks](launch-checks.md)

## Verify checkout before enabling it

1. Record the approved merchant account, available card and wallet methods, charges and settlement terms. For Manga print and Merchandise, record the actual delivery service and rates. The selling department keeps purchase and payment records.
2. Use a Vercel preview with a separate test database. Configure the preview's HTTPS origin in `APP_ORIGIN`. Supply `PAYMONGO_MODE` as `test`, a test `PAYMONGO_SECRET_KEY`, and the `PAYMONGO_WEBHOOK_SECRET` for that endpoint. Register `/api/payments/paymongo` for `checkout_session.payment.paid` and verify PayMongo can reach that preview's callback. Enable `V2_CHECKOUT_ENABLED` only for that test deployment. [Provider setup](https://docs.paymongo.com/docs/payment-channels-hosted-checkout-quick-start) · [Signature verification](https://docs.paymongo.com/docs/developer-tools-webhook-setup-management)
3. Open checkout from a real offer in the test environment. Check that retries reuse the original provider session. Complete a test payment, confirm the paid event opens the correct order or entitlement, and verify that a repeated or wrong-mode event creates no second sale. Check a late physical payment and the related refund case. A success redirect alone leaves the purchase pending.
4. Verify refund approval and completion using the original charge and the provider's refund evidence. The authorized operator submits the refund with the provider and records its confirmation against the original purchase. Verify physical dispatch and delivery with actual carrier evidence before enabling the live flow.
5. Set production-only live credentials and live webhook details after the operating checks pass. Verify the same signed callback and report cutoff rules. Keep disabled while provider and carrier agreements or source approvals are missing.

A purchase holds a durable checkout reference. If the provider's creation response or binding fails, keep the original reference pending. A trusted operator checks the merchant dashboard for the original session and binds the verified session to that claim. A new session may be considered only after the operator establishes that there is no payable original session. Keep webhook verification available to reconcile existing charges when new checkout is paused.

## Release financial summaries to HQ

1. The department finance reviewer reconciles the Manila month. For Manga and Merchandise, every day needs a valid commercial close against its current records. An updated ledger invalidates the affected day's close.
2. The authorized department database operator builds the candidate with `department_transport.finance_month_candidate` using the first day of the month, revision and reviewed cutoff. Save the output and the SHA-256 of its PostgreSQL JSONB text. Record the approved version in `department_transport.finance_release` with the reconciliation and disclosure references, the digest and approval window.
3. HQ independently authorizes the same source, report type, month, revision and digest, then queues that permission through the existing signed transfer. Verify staging before approving publication for the intended audience.
4. Review a correction as a new revision. Reconcile the affected days again and verify the revised digest and access grant. Revoke stale approvals when the supported evidence or authorization changes.

Use the new routes for `manga_book_sales_monthly`, `anime_subscriptions_monthly`, and `merch_sales_monthly`. Small cohorts are withheld. Individual buyer ranking stays with Merchandise. A live report requires authorized transactions and reviewed coverage. [Scheduled transfer guide](../scheduled-transfers.md) · [Report definitions](close-and-report.md)

## Production verification

The three department database exports and six HQ signed routes are installed. The HQ reporting screens enforced audience approval and the transfer scheduler completed 60 of 60 runs during the hour checked. No finance releases were approved, so the live transfer check is pending an actual reconciled month. All three checkout endpoints reported that payments are unavailable. Merchant credentials, physical shipping rates and carrier arrangements are required before enabling live checkout. [HQ reports](https://admin-nu-rose.vercel.app/executive) · [Launch checks](launch-checks.md)
