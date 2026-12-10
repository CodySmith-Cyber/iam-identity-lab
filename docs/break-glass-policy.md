# Break-Glass (Emergency Access) Policy — Lab

Break-glass accounts exist for one scenario: you are locked out of the tenant — a bad Conditional Access policy, an MFA outage, a misconfigured exclusion — and the only way back in is an account that bypasses the thing that broke. This policy describes the **practice**. It contains no real credentials, and the real lab passwords are never written in this repository.

## Rules

1. **Two accounts, always.** `breakglass1` and `breakglass2` (lab naming). One account can itself get locked, expire, or be unavailable; two is the minimum for a control you bet the tenant on.
2. **Global Administrator, permanently assigned.** Break-glass is the one deliberate exception to "no standing Global Admin" — an emergency account that needs approval or PIM elevation during an outage may not work when the elevation system is what's broken.
3. **Excluded from every Conditional Access policy.** Each policy's exclusion list names both accounts, and the exclusion is verified every time a policy is created or edited. Also exclude them from MFA registration campaigns that could block sign-in.
4. **Not used for daily work. Ever.** Routine admin tasks run under named admin accounts with scoped roles. A break-glass sign-in outside an emergency or a scheduled test is treated as an incident.
5. **Credentials stored offline, split from daily systems.** Long, randomly generated passwords, written/stored offline (e.g., sealed envelope in a locked location and/or a password-manager emergency kit), with the two accounts' credentials **not stored together**. Never in this repo, never in email, never in a notes app synced to the tenant being protected.
6. **Cloud-only accounts.** Break-glass accounts are created in Entra ID directly (not synced from on-prem AD), so an on-prem failure or sync problem cannot take them down with everything else.
7. **Every sign-in is reviewed.** Any successful break-glass sign-in triggers a same-day review: was it a test, an emergency, or unexplained? Unexplained = incident response. (In a licensed production tenant this is an automated alert; in this lab it is a manual Phase 6 log check.)
8. **Tested quarterly.** Sign in with each account on a schedule, confirm access works, document the test (date, account, result) in the log below, and rotate the password after any real emergency use.
9. **No mailbox, no licenses, no extras.** The accounts hold no subscriptions or data beyond what emergency administration requires — there is nothing in them worth attacking and nothing to lose if they are disabled in a crisis.

## Lab Test Log

| Date | Account | Tested by | Result | Notes |
|---|---|---|---|---|
| | breakglass1 | | ☐ Pass ☐ Fail | |
| | breakglass2 | | ☐ Pass ☐ Fail | |

## Why This Matters (the 30-second version)

Conditional Access is powerful enough to lock an entire organization — including its admins — out of its own tenant. Break-glass accounts are the pre-planned escape hatch: excluded from the policies, useless for daily work, watched closely, and tested before the day they're actually needed. An IAM candidate who can explain *why* the exclusion exists — and why the accounts are still monitored despite it — understands the trade-off, not just the setting.
