# Evidence — Entra ID IAM Lab

Screenshots from the lab run in a personal Microsoft 365 test tenant, December 10, 2026. All users are fictional. Tenant identifiers (tenant domain, user principal names, and object IDs) have been blacked out in the images marked "redacted"; the fictional users' display names remain visible.

## 01 — Three Conditional Access policies created
![Conditional Access policies](01-conditional-access-policies.png)
**What it shows:** The Conditional Access policy list: CA-01 Require MFA – Admins, CA-02 Require MFA – Pilot, CA-03 Block Legacy Auth (captured in report-only mode, as first created).
**What it proves:** The three policies at the core of the lab were built. They were later switched on and tested — admins and pilot users received MFA prompts at sign-in while a standard user outside the policy scope signed in with a password only, proving the policy boundary worked.

## 02 — CA-03 Block Legacy Auth, policy detail
![CA-03 policy details](02-ca03-block-legacy-auth.png)
**What it shows:** CA-03's configuration: all users, all resources, block access for Exchange ActiveSync and other legacy clients, with 3 users excluded (the break-glass and pilot exclusions).
**What it proves:** Legacy authentication is blocked tenant-wide by policy, with deliberate exclusions so the lab can't lock itself out.

## 03 — Joiner profile (redacted)
![Joiner user profile](03-joiner-user-profile-redacted.png)
**What it shows:** The Entra ID profile of fictional user Sam Okafor, created December 10, 2026, 7:49 PM, account enabled, member of 2 groups.
**What it proves:** The joiner step of the joiner/mover/leaver lifecycle run — a new hire provisioned with group memberships. Sam was later moved to a new department (mover) and finally disabled at offboarding (leaver). Tenant UPN and object ID are blacked out.

## 04 — Access review result (redacted)
![Access review result](04-access-review-result-redacted.png)
**What it shows:** SG-Finance-Staff group membership after the Phase 5 access review: exactly 1 direct member remains.
**What it proves:** The access review did its job — the planted out-of-place member (fictional user Victor Lume) was removed by the review's auto-apply results, leaving only the legitimate member. The remaining member's email and object ID are blacked out.
