# What–Why Puksaan — Loxada-wide standard

Applies to all four production systems, every role, every page and every state. An element must justify its existence. Being common on other websites or visually attractive is not justification.

For every individual text, label, button, filter, card, section, icon, field, information item and interaction, ask:
1. Why does it exist?
2. Who specifically needs it?
3. What decision or action does it support?
4. Is this the correct place and time to show it?
5. Is it redundant, misleading or unnecessary?
6. Can it be removed, combined, simplified or relocated?
7. Does its existence make sense in the underlying business process?

Review the business process and role first, then the page purpose, then every element. Record the decision (keep, remove, combine, simplify, relocate or conditional) and its reason. Required disclosures, accessibility, security, error recovery and user feedback count as valid purposes; do not remove them merely for visual minimalism.

One primary task per shell view. Unrelated workflows belong in dedicated views. Do not create a scrollable collection of unrelated panels. Keep primary actions clear; conditionally show secondary controls only when useful. Filters auto-apply without whole-page reloads. Use real data and preserve authoritative validation. Do not display fictitious operational facts as real.

Responsive components have deliberate minimum and maximum dimensions. Loading skeletons match the destination page, role, responsive layout and component dimensions; never invent unrelated loading content.

QA gate: check desktop/mobile layouts, empty/loading/error/permission states, keyboard and touch operation, data truth, and the complete relevant business workflow. Report unverified checks honestly. A build passing is not the same as UI or workflow passing.

Merchandise-specific rule: the entire catalog product box (not just artwork) is 1:1 across responsive widths. Preserve legibility by reducing the number of columns rather than squeezing content; use the details page for additional information.

## Design-choice defense (mandatory)
For every retained element also justify its form: control type, placement, prominence, typography, spacing, visual grouping, default selection, responsive behavior, loading and feedback. Compare plausible alternatives; keep only the design that supports the actual decision or action with the least unnecessary effort. Familiar patterns alone do not justify a feature. Start from the highest-level role and process and work down to each visible element. Design overview last, after functional workspaces mature. Document the reason and evidence; distinguish implemented behavior from proposals and unverified QA.
