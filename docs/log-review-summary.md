# Log Review Summary — IAM Identity Lab

**Date:** December 10, 2026
**Reviewer:** Cody Smith (lab admin)
**Scope:** Sign-in logs and audit logs generated during Phases 1–5 of this lab, with a focused review of the Phase 4 joiner/mover/leaver exercise (fictional user "Sam Okafor").

## Finding 1 — A full identity lifecycle is traceable end to end in the audit log

Filtering audit logs (Category: UserManagement) on the leaver account shows the entire lifecycle in order, every action attributed to the admin who performed it:

| Time (ET) | Activity | What it represents |
|---|---|---|
| 7:49 PM | Add user / Update PasswordProfile | Joiner — account created |
| 7:49 PM | Set user manager | Joiner — reporting line set at provisioning |
| 7:50 PM | Update user | Mover — title/group/role changes for the promotion |
| 7:52 PM | Disable account | Leaver — sign-in blocked **first**, before cleanup |
| 7:53 PM | Update StsRefreshToken | Leaver — sessions/tokens revoked |
| 7:53 PM | Update user | Leaver — group memberships and role removed |

Takeaway: if it isn't in the audit log, it didn't happen. The leaver sequence (disable → revoke → strip) is provable from the log alone, in the right order.

## Finding 2 — The logs tell you what the system actually did, not what you thought you configured

During Phase 3, the first MFA test failed: a pilot user signed in with no MFA challenge. The sign-in log's Conditional Access tab showed the policy result as **Not applied / report-only** — the three Conditional Access policies had been created in **Report-only** mode and never flipped to **On**. Report-only evaluates and records; it never enforces.

Takeaway: "I created the policy" is not "the policy is enforcing." Verify state in the policy list, then confirm effect in the sign-in log. After flipping all three policies to On, the same test produced the expected results: pilot users (Ruth Aveline, Grace Tallis) challenged for MFA; a non-pilot user (Ivy Serrano) signed in with password only.

## Finding 3 — Break-glass accounts: zero sign-ins

Sign-in log review for both break-glass accounts shows **no sign-ins** since creation. That is the expected state: emergency accounts that appear in the sign-in logs on an ordinary day are an incident, not a convenience.

## Monitoring habits I would keep in a real job

1. **Daily failed-sign-in review** — failures are where password spraying and stale leaver accounts show up first.
2. **Alert on any break-glass sign-in** — those accounts should be silent; any use gets reviewed the same day.
3. **Weekly audit-log scan for privilege changes** — role assignments and group adds for admin groups, compared against approved access requests.
4. **Read the Conditional Access tab before changing a policy** — know what the last sign-ins actually evaluated before tuning anything.

## What surprised me

How much of the troubleshooting was *reading* rather than fixing. Both Phase 3 problems (policies in report-only; my own first check landing on non-interactive sign-ins instead of the interactive one) were solved by finding the right log entry and believing what it said.
