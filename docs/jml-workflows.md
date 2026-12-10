# Joiner / Mover / Leaver (JML) Workflows

The identity lifecycle is where IAM succeeds or fails in real organizations. These workflows are the process layer for [Lab Guide Phase 4](lab-guide.md). Timelines are lab targets modeled on common practice — in a real job, the employer's policy sets the numbers.

**Golden rules for all three flows**

- Every change starts from an approved [access request](../templates/access-request-template.md) — no ticket, no access.
- Provision to the [role matrix](../data/role-matrix.csv), not to what the last person in the job happened to have.
- Verify after every change: access works, *and* access that should not exist doesn't.
- Document what was done, by whom, and when — the audit log plus the ticket are the evidence.

---

## 1. Joiner — New Hire Provisioning

| Step | Owner | Target timing | Action |
|---|---|---|---|
| 1 | Hiring manager | Before start date | Submit access request: name, department, title, manager, start date |
| 2 | HR | Before start date | Confirm hire; IT notified from HR record, not from hallway requests |
| 3 | IT / IAM | Account ready by start of Day 1 | Create account (`first.last` UPN), set department/title/manager attributes |
| 4 | IT / IAM | Day 1 | Add groups: department Staff group + SG-All-Staff. **No directory roles** unless the role matrix says so |
| 5 | IT / IAM | Day 1 | MFA registration required at first sign-in; help desk assists if the user is stuck |
| 6 | IT / IAM | Day 1 | Verification: sign-in test, app access matches role matrix, negative test (another department's data is *not* reachable) |
| 7 | IT / IAM | Day 1 | Close the ticket with groups granted + verification result recorded |

**Failure modes to avoid:** copying an existing user's access ("make him like Dave") — it copies Dave's accumulated privilege creep too; granting access before the start date; forgetting the manager attribute (breaks approvals and access reviews later).

## 2. Mover — Role Change / Promotion

| Step | Owner | Target timing | Action |
|---|---|---|---|
| 1 | New manager | Before effective date | Submit access request describing the new role |
| 2 | Data owners (old + new) | Before effective date | Approve removal from old role and addition to new role |
| 3 | IT / IAM | Effective date | **Remove old group(s) first**, then add new group(s) |
| 4 | IT / IAM | Effective date | Adjust directory roles: remove old role assignments; add new ones per the matrix (e.g., Support Lead → Helpdesk Administrator), time-boxed or PIM-eligible where licensed |
| 5 | IT / IAM | Effective date | Verification: new access works; **old access is gone** — test it, don't assume it |
| 6 | IT / IAM | Effective date | Close ticket with before/after membership recorded |

**Failure modes to avoid:** add-before-remove (creates an overlap window with combined access); never removing the old access at all — this is *privilege creep*, the #1 finding in access reviews; leaving a directory role behind after a move out of IT/support.

## 3. Leaver — Departure Deprovisioning

| Step | Owner | Target timing | Action |
|---|---|---|---|
| 1 | HR + manager | Termination confirmed | Notify IT immediately — same business day; for involuntary departures, IT is notified *before or as* the employee is informed, per HR direction |
| 2 | IT / IAM | **Within 4 business hours** of notification (lab target) | **Block sign-in** (disable account) and **revoke sessions/refresh tokens** — order matters: disable first, tidy later |
| 3 | IT / IAM | Same day | Remove all security group memberships and all directory role assignments |
| 4 | IT / IAM | Same day | Transfer/preserve data per policy (manager access to mailbox/files is a separate approved request — never automatic) |
| 5 | IT / IAM | Same day | Verification: sign-in attempt fails; user appears in zero groups; audit log shows disable → revoke → remove sequence |
| 6 | IT / IAM | Per retention policy | Delete the account after the defined retention window, or retain disabled with a documented reason and review date |
| 7 | IT / IAM | Same day | Close ticket with timestamps for each action |

**Failure modes to avoid:** disabling the account but leaving active sessions/tokens alive; removing groups but forgetting a directory role; deleting the account immediately when policy requires retention for investigation or audit; the "we'll get to it Friday" leaver — every day a departed user's access lives is unowned risk.

---

## How These Flows Show Up in the Lab

- **Phase 4** runs all three flows back-to-back on one fictional user (join as Support Agent → move to Support Lead → leave), producing before/after evidence at each step.
- **Phase 5** access reviews exist to catch what these flows miss — especially mover leftovers.
- **Phase 6** log review verifies the leaver flow end-to-end from the audit log's point of view.
