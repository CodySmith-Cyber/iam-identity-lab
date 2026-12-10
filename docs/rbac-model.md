# RBAC Model — Fictional Lab Company

This model defines access for the fictional company used throughout the IAM lab. The machine-readable version is [`data/role-matrix.csv`](../data/role-matrix.csv). All people and data are invented; the design patterns are the real content.

## Design Principles

1. **Access comes from groups, not people.** Applications and sites are assigned to security groups. A person gets access by joining the right group — and loses it by leaving the group. No direct user assignments except documented exceptions.
2. **Directory roles are separate from app access.** Being an HR Manager confers *no* Entra admin rights. Directory roles (Helpdesk Administrator, User Administrator) are granted to named IT/support roles only.
3. **Least privilege by default.** Every role gets the minimum the job needs. When in doubt, the answer is a smaller group, a scoped role, or a time-boxed assignment.
4. **No standing Global Admin.** Day-to-day IT work runs on scoped roles. Global Administrator exists only on the primary lab admin account and the two break-glass accounts.
5. **Managers approve, IT provisions.** Business authority (manager + data owner) approves access; IT executes and documents it. Neither side does both halves alone.

## Group Naming Convention

`SG-<Department>-<Level>` — e.g., `SG-Finance-Staff`, `SG-Finance-Managers`, `SG-Support-Leads`.

- **Staff** = standard department access
- **Managers / Leads** = staff access **plus** app-level approvals and reporting
- **SG-All-Staff** = baseline access for every employee (core M365 apps)
- **SG-IAM-Admins** = the small IT identity team persona

## Role Summary

| Group | Directory role | App-level rights | Key limit |
|---|---|---|---|
| SG-HR-Staff | None | HRIS standard user | No Finance/Sales data |
| SG-HR-Managers | None | HRIS approver | Still no directory rights |
| SG-Finance-Staff | None | Finance app standard | No HR data |
| SG-Finance-Managers | None | Finance approver | Approvals are app-level only |
| SG-Sales-Staff | None | CRM own accounts | No cross-department sites |
| SG-Sales-Managers | None | CRM team reporting | Reporting ≠ data ownership |
| SG-Support-Staff | None | Ticketing standard | No password resets |
| SG-Support-Leads | Helpdesk Administrator | Ticketing assign/close | Cannot reset admin accounts |
| SG-Operations-Staff | None | Operations app standard | Department-scoped |
| SG-Operations-Managers | None | Operations approver | App-level only |
| SG-IT-Staff | User Administrator* | Limited admin portals | No Global Admin, ever |
| SG-IAM-Admins | User Admin + Groups Admin | Entra admin center | Scoped roles instead of Global Admin |
| Break-glass (named accounts) | Global Administrator | All | Emergency use only, CA-excluded, monitored |

\* Via PIM eligible assignment when P2 is licensed; otherwise time-boxed with a monthly manual review reminder. See the role matrix for per-role review cadence.

## Least-Privilege Notes (the reasoning an interviewer wants to hear)

- **Why Helpdesk Administrator and not User Administrator for Support Leads?** Leads need password resets and basic user support, not user creation/deletion or group control. Helpdesk Administrator is the smaller tool that does the job — and it structurally cannot reset admin accounts.
- **Why two roles for the IAM persona instead of Global Admin?** User Administrator + Groups Administrator covers user lifecycle and group management. It cannot change tenant-wide settings, billing, or Conditional Access the way Global Admin can — smaller blast radius if the account is misused or compromised.
- **Why are manager rights app-level?** Approving an expense or an HR record is a *business* decision inside an application. Putting it in a directory role would hand out tenant-wide power to solve an app-sized problem.
- **Why SG-All-Staff?** A single baseline group keeps joiner provisioning to "department group + all-staff" — two memberships, no checklist of core apps to remember, and nothing sensitive rides on it.
- **Exception rule:** any access outside this model requires an [access request](../templates/access-request-template.md) naming the business reason and an expiry date. Exceptions without expiry dates are not approved.
