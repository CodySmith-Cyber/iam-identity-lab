# Interview Talking Points — IAM Lab

How to talk about this lab honestly and well. The framing that works: **"I built a personal lab to practice the IAM fundamentals my coursework covers."** Never present lab work as employer experience — interviewers respect the lab *because* it's self-driven, and the honesty is the point.

## The 60-Second Summary

> "IAM is my focus area within cybersecurity, so I built a Microsoft Entra ID lab with a fictional company — twelve users, six departments. I provision users from a CSV with Microsoft Graph PowerShell, assign access through security groups and an RBAC model instead of one-off grants, and I practice the full joiner/mover/leaver lifecycle. I roll Conditional Access out the safe way — report-only first, then a pilot group — and I finish with an access review and a sign-in log review, the same evidence trail a real IAM team produces."

## Help Desk Interviews — connect the lab to Tier 1 work

| They ask about | What the lab gave you |
|---|---|
| Password resets & account lockouts | Why resets require identity verification first; how Helpdesk Administrator is scoped so support can reset user passwords but not admins' |
| MFA problems | You walked test users through Authenticator registration yourself — you know where users get stuck and what the registration flow looks like from their side |
| "User can't access X" | Your first questions are now IAM questions: Which group should grant it? Is the user in it? Did they recently change roles (mover problem)? You check membership and sign-in logs before touching anything |
| Escalation | You know what belongs to IAM vs. help desk: policy changes, role assignments, and access outside the role matrix get a ticket and an approval, not a hallway fix |
| Documentation | Every lab change has a request form, a provisioning record, and a verification step — the same habit as a well-written ticket |

**A story to have ready:** "In my lab leaver exercise, I disabled the account but initially forgot to revoke the sessions — the audit log review in the next phase is what caught it. Now disable → revoke → remove is a checklist for me, in that order."

## IAM / Security Interviews — go one level deeper

- **RBAC design:** "I separated *directory roles* from *app access*. Managers approve things inside applications; they hold zero tenant admin rights. My support lead gets Helpdesk Administrator, not User Administrator, because it's the smallest role that does the job — and it structurally can't reset an admin's password."
- **Conditional Access rollout:** "Report-only first, always, with break-glass accounts excluded from every policy. I reviewed the would-have-blocked results in sign-in logs before promoting anything to a pilot group."
- **Privilege creep:** "Movers are where access goes wrong. My mover workflow removes the old group before adding the new one, and my access review exists specifically to catch what that process misses."
- **Break-glass:** "Two cloud-only Global Admin accounts, excluded from CA, credentials stored offline and separately, sign-ins reviewed, tested quarterly. It's the escape hatch for the day a policy locks the admins out — which is a when, not an if, if nobody plans for it."
- **Automation:** "I provision from a CSV with Graph PowerShell — confirmation prompt, placeholder guard, idempotent, passwords to console only. Provisioning from a source file means the process is repeatable and auditable instead of twelve manual creations."

## Questions You Can Ask Them (shows IAM thinking)

- "How does your team handle joiner/mover/leaver — is it HR-driven, and where do movers usually break down?"
- "Do you run access reviews in Entra ID Governance, or is certification still manual?"
- "How is Conditional Access change-managed — do new policies start in report-only here?"

## Honesty Guardrails

- Say "in my lab" / "in a personal tenant" — once per answer is enough; don't oversell or undersell.
- If asked about Okta or another IdP you haven't used: "My hands-on work is in Entra ID; the concepts I practiced — SAML/OIDC federation, group-based assignment, lifecycle states — are the same model Okta uses, and I'd expect to ramp on the console quickly." That's true, and it's a better answer than bluffing.
- Licensing limits are a fair talking point, not an embarrassment: knowing CA needs P1 and access reviews need P2 is exactly the kind of detail working IAM staff deal with daily.
