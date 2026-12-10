# Access Review — Template & Reviewer Instructions

Use one copy of this template per review cycle. It works for both paths in [Lab Guide Phase 5](lab-guide.md): as the record for a manual review, or as the working notes alongside an Entra ID Governance access review.

## Review Details

| Field | Value |
|---|---|
| Review name | |
| Review period | |
| Scope (groups / roles / apps) | |
| Reviewer(s) | |
| Review method | ☐ Entra ID Governance (P2) ☐ Manual (export + this template) |
| Start date / Due date | |
| Source data | Group membership export dated: ______ |

## Reviewer Instructions

1. **You are certifying access, not rubber-stamping it.** Every "Confirm" below is your statement that this person still needs this access for their current job.
2. Check each member against the [role matrix](../data/role-matrix.csv): right department? right level (Staff vs. Manager/Lead)? still in that role (movers are the usual problem)?
3. For each member choose exactly one decision:
   - **Confirm** — access is appropriate and current.
   - **Remove** — access is no longer needed (role change, departure, never should have had it). Removal happens the same day the review closes.
   - **Investigate** — you cannot tell from the data; note what you need and who owes the answer. Investigate items do **not** silently become Confirm.
4. Directory role assignments (Helpdesk Administrator, User Administrator, anything admin) get extra scrutiny: if you cannot name the business reason in one sentence, the decision is Remove or Investigate.
5. Break-glass accounts are **not** reviewed here — they are governed by the [break-glass policy](break-glass-policy.md) and tested separately.

## Membership Review Table

| # | User (fictional) | Group / Role | Decision (Confirm / Remove / Investigate) | Justification | Action taken & date |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |
| 6 | | | | | |
| 7 | | | | | |
| 8 | | | | | |

## Findings Summary

- Total memberships reviewed: ______
- Confirmed: ______
- Removed: ______
- Investigate (open): ______
- Recurring problem noticed (e.g., movers keeping old access): ______________________

## Evidence Attached

- ☐ Membership export used for this review (file name/date): ______________
- ☐ Removal actions verified in audit log (Phase 6 spot-check)
- ☐ Screenshot of Governance review results (Path A only)

## Sign-Off

| | Name | Signature / initials | Date |
|---|---|---|---|
| Reviewer | | | |
| IAM / IT reviewer of removals | | | |
| Manager (acknowledged) | | | |

*Sign-off means: decisions above were made by the named reviewer, removals were executed and verified, and open Investigate items have an owner and a follow-up date.*
