# IAM Identity Lab — Microsoft Entra ID

**Author:** Cody Smith — CompTIA A+ certified IT professional, U.S. Navy veteran, UMGC cybersecurity student
**Focus area:** Identity and Access Management (IAM)
**Status: 🛠️ Lab plan / in-progress build.** This repository is a guided lab I am building myself in a personal test tenant. It is **not** employer experience and nothing here is presented as completed production work. Each phase below gets checked off — with evidence — only after I have actually run it.

---

## Purpose

IAM job postings consistently ask for the same core skills: Microsoft Entra ID / Active Directory, MFA and SSO concepts, Conditional Access, role-based access control (RBAC), and user provisioning through the joiner/mover/leaver (JML) lifecycle. This lab builds those skills hands-on in a safe, fictional environment:

- Create and manage fictional users, departments, and security groups
- Assign access by **role and group**, never by individual favor
- Roll out MFA and Conditional Access the safe way: report-only first, then a pilot group
- Run a full joiner → mover → leaver lifecycle exercise
- Perform an access review and document the decisions
- Read sign-in and audit logs like an analyst
- Protect emergency ("break-glass") access the right way

## Skills Demonstrated (as each phase is completed)

| Skill area | Where it is practiced |
|---|---|
| Identity lifecycle (joiner / mover / leaver) | [Lab Guide, Phase 4](docs/lab-guide.md) · [JML Workflows](docs/jml-workflows.md) |
| RBAC & least privilege | [RBAC Model](docs/rbac-model.md) · [Role Matrix (CSV)](data/role-matrix.csv) |
| Group-based access management | [Lab Guide, Phase 2](docs/lab-guide.md) · [Scripts](scripts/README.md) |
| MFA enrollment support | [Lab Guide, Phase 3](docs/lab-guide.md) |
| Conditional Access (report-only → pilot) | [Lab Guide, Phase 3](docs/lab-guide.md) |
| SSO concepts (SAML / OIDC, app assignments by group) | [Lab Guide, Phase 3](docs/lab-guide.md) |
| Access reviews / identity governance | [Lab Guide, Phase 5](docs/lab-guide.md) · [Access Review Template](docs/access-review-template.md) |
| Break-glass / emergency access accounts | [Break-Glass Policy](docs/break-glass-policy.md) |
| Sign-in & audit log review | [Lab Guide, Phase 6](docs/lab-guide.md) |
| PowerShell automation (Microsoft Graph) | [Scripts](scripts/README.md) |
| On-prem Active Directory DS (optional extension) | [Lab Guide, Phase 7](docs/lab-guide.md) |

## Architecture Overview

```mermaid
flowchart TD
    A[Lab Admin<br/>Cody - Global Admin, used sparingly] --> T[Microsoft Entra ID<br/>LAB tenant only]
    T --> U[Fictional Users<br/>12 lab accounts]
    U --> G[Security Groups<br/>by department & role]
    G --> R[RBAC<br/>Entra roles + app assignments]
    G --> CA[Conditional Access<br/>Report-only → Pilot → On]
    CA --> APPS[Apps<br/>Microsoft 365 / Graph Explorer]
    T --> LOGS[Sign-in & Audit Logs]
    LOGS --> AR[Access Reviews<br/>Phase 5]
    AR --> G
    BG[Break-Glass Accounts x2<br/>Excluded from CA - Monitored] -.-> T
    AD[Optional: Windows Server Eval VM<br/>AD DS - OUs & GPOs] -.->|Compare / hybrid concepts| T
```

## Lab Phases & Status

- [x] **Phase 0** — Tenant & lab setup (licensing notes in the guide) — completed Dec 10, 2026 (Business Standard trial tenant, ends Jan 9, 2027; break-glass accounts created)
- [x] **Phase 1** — Fictional users & departments — completed Dec 10, 2026 (12 users created by script, managers assigned, verified in Entra admin center)
- [x] **Phase 2** — Security groups & RBAC role assignments — completed Dec 10, 2026 (groups created by script; Grace Tallis = Helpdesk Administrator, Ruth Aveline = User Administrator; staff negative-space check passed)
- [x] **Phase 3** — MFA registration + Conditional Access (report-only → pilot) — completed Dec 10, 2026 (Entra ID P2 trial; CA-01 admins MFA, CA-02 pilot MFA, CA-03 block legacy auth, all On with break-glass exclusions; verified live: Ruth and Grace challenged for MFA, Ivy (non-pilot) password-only)
- [x] **Phase 4** — Joiner / Mover / Leaver lifecycle exercise — completed Dec 10, 2026 (Sam Okafor: joined as Support Agent → promoted to Support Lead, old group removed, Helpdesk Admin granted, MFA triggered, admin-password-reset correctly refused → offboarded: sign-in blocked, sessions revoked, groups/roles stripped, sign-in failure verified; account left disabled to preserve the audit trail)
- [x] **Phase 5** — Access review (P2 governance feature, or manual fallback) — completed Dec 10, 2026 (Entra ID Governance review of SG-Finance-Staff by Lena Voss: Omar Haddad approved; planted misfit Victor Lume denied with justification and removed automatically by auto-apply)
- [x] **Phase 6** — Sign-in & audit log review — completed Dec 10, 2026 (see [log review summary](docs/log-review-summary.md): full Sam Okafor lifecycle traced in audit logs, report-only root cause documented, break-glass accounts confirmed at zero sign-ins)
- [ ] **Phase 7 (optional)** — On-prem AD DS in a Windows Server evaluation VM

Full step-by-step instructions: **[Lab Guide](docs/lab-guide.md)**

## Evidence to Capture (per phase)

Evidence is what turns "I read about IAM" into "I can show my work." Capture for every phase:

| Evidence | Rules |
|---|---|
| Screenshots of key portal screens | Crop tightly; blur any tenant name/ID, UPNs stay fictional-user only |
| Group membership export (CSV) | From the portal or Graph PowerShell |
| Conditional Access policy summary | Policy name, state (report-only/on), who is included/excluded |
| Sign-in log findings | Date, fictional user, result, CA policy applied — no real IPs (lab IPs get redacted) |
| Completed templates | [Access request](templates/access-request-template.md) and [access review](docs/access-review-template.md) filled in for the lab scenarios |
| Short written summary | What I did, what broke, what I would do differently |

## Safety Rules (non-negotiable)

1. **Lab tenant only.** Never practice in an employer's, school's, or any production tenant.
2. **Fictional users only.** Every account in `data/lab-users.csv` is an invented person. No real people's names, emails, or data.
3. **No real credentials in this repo.** No passwords, tenant IDs, client secrets, certificates, or recovery codes — ever. Lab passwords are generated by the scripts, shown once on the console, and never committed.
4. **Break-glass accounts are excluded from Conditional Access** — and monitored. Locking yourself out of your own lab is the classic beginner mistake; the [break-glass policy](docs/break-glass-policy.md) exists so it doesn't happen.
5. **Report-only before enforcement** on every Conditional Access policy.
6. **Publish nothing identifiable:** no tenant GUIDs, no verified domains you own, no real sign-in IPs in screenshots or logs.

## Repository Layout

```
iam-identity-lab/
├── README.md
├── docs/
│   ├── lab-guide.md              # Step-by-step build phases 0–7
│   ├── rbac-model.md             # RBAC design & least-privilege notes
│   ├── jml-workflows.md          # Joiner / mover / leaver processes
│   ├── access-review-template.md # Reviewer instructions & sign-off
│   ├── break-glass-policy.md     # Emergency access account rules
│   └── interview-talking-points.md
├── data/
│   ├── lab-users.csv             # 12 fictional users
│   └── role-matrix.csv           # Department → group → access mapping
├── scripts/
│   ├── README.md
│   ├── create-lab-users.ps1      # Microsoft Graph PowerShell
│   └── assign-group-membership.ps1
└── templates/
    └── access-request-template.md
```

## Licensing Reality Check

Some features in this lab are **not free**, and the guide says so at each step:

- **Conditional Access** requires Microsoft Entra ID **P1** (or a trial).
- **Access reviews, Privileged Identity Management (PIM), and Identity Protection** require **P2** (or a trial).
- Trials are time-limited — the guide recommends activating a trial only when you are ready to complete Phases 3 and 5 in the same window, and using the documented **manual fallbacks** (security defaults, manual access review) everywhere else.

## Related Portfolio Projects

- **Home Network Security Lab** — Ubuntu Server, Docker, AdGuard Home, Suricata IDS, WireGuard
- **Cybersecurity GRC Portfolio** — risk register, access control policy, NIST CSF mapping (the access-control work there pairs directly with this IAM lab)
- **Help Desk Troubleshooting Labs** — structured Tier 1 ticket write-ups

## Connect

- GitHub: https://github.com/CodySmith-Cyber
- LinkedIn: https://www.linkedin.com/in/cody-smith-5ab07b152
