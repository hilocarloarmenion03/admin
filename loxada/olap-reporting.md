# Loxada OLAP reporting standard

Apply this standard to analytical reports in every Loxada repository and system, including future systems. The approved business rules and report definitions come from [Loxada V1.0](https://github.com/hilocarloarmenion03/loxadaentertainmentscompany/blob/main/knowledge/specification/v1.0.md). Use the dimensions and measures that the workflow supports.

| Operation | What a report must let people do |
| --- | --- |
| Slice | Filter by one dimension, such as account type, access status, or reporting period. |
| Dice | Combine filters across dimensions. Allow multiple values in a dimension when that can change the result meaningfully. |
| Drill down | Move to a finer level in a real hierarchy, such as year → quarter → month. Where useful, select a specific period heading to focus the report. |
| Drill up | Return to a broader level. Keep filters the user applied independently, including the selected date range. |
| Pivot | Move dimensions between rows and columns while preserving filters, the measured population, and the grand total. |
| Drill through | Open authorized records that reconcile with the selected count. Keep the same filters through detail navigation and pagination. Leave aggregate-only counts unlinked. |

Show the active filters, date grouping, and any drill focus. Keep the filter range independent from a drill focus. Use Asia/Manila calendar boundaries for shared calendar reports. Keep account actions and other operational forms separate from analysis. A queue or alert can link to a report for deeper analysis. When a suitable hierarchy or dimension is unavailable, document the limitation alongside the report.

Define each metric's grain, source, business date, inclusion rules, access scope, and freshness. Distinguish zero from unavailable data and current state from historical state. Verify slice and dice, drill transitions, pivot invariance, subtotal reconciliation, role boundaries, and exact drill-through on the reports that provide it.

The Account Access reference implementation spans [HQ](../README.md), [Manga & Light Novel](https://github.com/lozadatech01/mangalightnovel/blob/main/docs/bi-standard.md), [Anime](https://github.com/hebratech01/anime/blob/main/docs/bi-standard.md), and [Merch](https://github.com/padregandatech01/merch/blob/main/docs/bi-standard.md).

See the [data warehousing glossary reference](data-warehousing-reference.md) for shared terminology on dimensional modeling, data integration, and governance.

## Report data

Use data produced by real, authorized actions and verified sources. Keep dummy, seeded, and invented figures out of app reports and exports. When the source workflow or evidence is missing, show **Unavailable**. Show zero only when a successful query establishes a valid empty result. Release approved department summaries to HQ under the V1.0 permission and disclosure rules. Before extending real capture to customer activity or new external sources, resolve the applicable authorization and privacy requirements.

## Exploring a business question

Open on a short set of business questions using supported measures. Each question starts an actual query or selects a valid analytical view. Put the result and its active scope first. Let users drill from a visible result into its next level, and provide an explicit way back to the parent. Use plain terms such as **Compare periods**, **Break down by title**, and **Swap rows and columns**.

Keep date, measure, and dimension filters available without crowding the result. Use a disclosure for custom scope and secondary comparisons. Use a report-specific browsing view as the main result. A user can choose a lead dimension, see its groups, and open one group or expand its related values. Supply a comparison table on demand for exact cell comparisons. Pivot changes which dimension leads and preserves the selection. Offer a keyboard-operable alternative for every direct table interaction. Keep table overflow local to the table, make its scroll area focusable where needed, and support the workflow at 320 CSS pixels. Read the keyboard, status, and reflow guidance alongside these patterns. [Metabase query builder](https://www.metabase.com/docs/latest/questions/query-builder/editor) · [Power BI drill mode](https://learn.microsoft.com/en-us/power-bi/consumer/end-user-drill) · [WCAG reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html)

Apply the same scope to results and totals. Preserve the current question and independent filters when drilling or pivoting. Recompute a rate from its additive inputs. Show a distinct count only at a grain the source can support. Use the closing balance for inventory and other snapshots. Keep the time period on the report so a partial selection is visible.

## Loading and recovery

Show an initial loading state for a slow route. During a query or form submission, announce the pending action and prevent duplicate submission. Keep the current result visible during an update where the framework can retain it. Use native controls, visible keyboard focus, and a polite status region for progress and results. Provide a clear recovery action for failures. Give empty selections, unavailable coverage, withheld figures, and missing access their own messages. Keep zero for verified empty coverage. [Next.js loading](https://nextjs.org/docs/app/api-reference/file-conventions/loading) · [Next.js route errors](https://nextjs.org/docs/app/api-reference/file-conventions/error) · [WCAG status messages](https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html)
