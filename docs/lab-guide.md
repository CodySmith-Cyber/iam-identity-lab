# Lab Guide — Microsoft Entra ID IAM Lab

**Status: lab plan / in-progress build.** Work through the phases in order and check them off in the [README](../README.md) only when each phase is actually done, with evidence captured. All users, groups, and scenarios are fictional. All work happens in a personal lab tenant — never a production tenant.

**Before you start:** read the [safety rules](../README.md#safety-rules-non-negotiable). The short version: lab tenant only, fictional users only, no real credentials or tenant IDs in this repo, report-only before enforcement on every Conditional Access policy.

---

## Phase 0 — Tenant & Lab Setup

**Goal:** a throwaway Entra ID tenant you fully control, with licensing that matches what each phase needs.

### Steps

1. **Get a lab tenant.** Options, in order of preference:
   - A Microsoft 365 trial tenant (business trial) — gives you Entra ID plus M365 apps to protect.
   - The Microsoft 365 Developer Program sandbox, **if you currently qualify** — availability and eligibility change; do not count on it.
   - A standalone Entra ID tenant with trial licenses added.
2. **Name things clearly.** Tenant display name should say LAB (e.g., "Cody Lab Tenant"). Your admin account is for lab administration only.
3. **Create the two break-glass accounts first** (see [break-glass policy](break-glass-policy.md)) — before any Conditional Access work exists. Use long random passwords, store them offline (paper in a sealed envelope / password manager emergency sheet), and exclude both accounts from every policy you create later.
4. **Record your licensing state** in your build notes: Free, P1, P2, or trial — and the trial end date if applicable.

### Licensing notes (read before planning Phases 3 and 5)

| Feature | Minimum license |
|---|---|
| User/group management, security defaults, per-user MFA | Entra ID Free |
| Conditional Access | **Entra ID P1** |
| Risk-based Conditional Access (Identity Protection) | **Entra ID P2** |
| Privileged Identity Management (PIM) | **Entra ID P2** |
| Access reviews (Entra ID Governance) | **Entra ID P2 / ID Governance** |

- Trials of P1/P2 are **time-limited** (check the current terms in the admin center when you activate — do not assume a duration). Strategy: do Phases 1–2 and 4 on free licensing, then activate a **P2 trial** and complete Phase 3 (Conditional Access) and Phase 5 (access reviews) inside that same window.
- **No trial, no problem:** Phase 3 can be studied with security defaults ON and policy settings documented but not created; Phase 5 has a manual fallback (export membership, review in a spreadsheet, record decisions in the [access review template](access-review-template.md)). Document which path you took — honesty about licensing limits is itself a portfolio signal.

**Evidence:** screenshot of the tenant overview (tenant name/ID blurred), licensing note, break-glass account creation dates (no passwords, ever).

---

## Phase 1 — Fictional Users & Departments

**Goal:** 12 fictional users across 6 departments, created consistently — by script, not by clicking 12 times.

### Steps

1. Review [`data/lab-users.csv`](../data/lab-users.csv): first/last name, department, job title, manager, primary security group. Every person is invented.
2. Run [`scripts/create-lab-users.ps1`](../scripts/create-lab-users.ps1) (see [scripts README](../scripts/README.md)). It prompts for confirmation, creates the users in your lab tenant with random one-time passwords shown **only on your console**, and sets managers in a second pass.
3. Verify in the Entra admin center: Users list matches the CSV; departments and job titles are set; each user's manager is correct.
4. Set the company name / usage location if the portal asks — usage location matters later for some license and policy behaviors.

**Concepts this teaches:** UPN naming conventions (`first.last@tenant`), directory attributes (department, job title, manager) as the raw material for dynamic groups and lifecycle automation, and why provisioning from a source file beats ad-hoc account creation.

**Evidence:** users list screenshot (fictional UPNs only), the script output (passwords cropped out).

---

## Phase 2 — Security Groups & RBAC Role Assignments

**Goal:** access follows **group membership**, and admin rights follow **named directory roles** — never individual, undocumented grants.

### Steps

1. Review the design first: [RBAC model](rbac-model.md) and [`data/role-matrix.csv`](../data/role-matrix.csv).
2. Run [`scripts/assign-group-membership.ps1`](../scripts/assign-group-membership.ps1) to create the security groups (SG-HR-Staff, SG-Finance-Managers, SG-All-Staff, etc.) and add each user to their primary group plus SG-All-Staff.
3. Assign **application access by group** (e.g., assign the CRM/Finance/HR apps or SharePoint sites to department groups, not to people). In a trial tenant, use whichever M365 apps/sites you have; the pattern matters more than the specific app.
4. Assign **Entra directory roles** per the matrix:
   - Support Lead → **Helpdesk Administrator**
   - IT Technician → **User Administrator** (eligible/time-boxed via PIM if you have P2; otherwise assign with a calendar reminder to review monthly)
   - IAM admin persona → **User Administrator + Groups Administrator** (not Global Admin)
   - Global Administrator → your admin account + the two break-glass accounts only
5. Double-check the negative space: staff groups have **no** directory roles. If a general user shows an admin role, you made a mistake — fix and note it.

**Concepts this teaches:** RBAC, least privilege, role separation (two scoped roles instead of Global Admin), and why "just make them admin" is the failure mode this lab exists to unlearn.

**Evidence:** group membership export, directory roles screenshot, completed role matrix.

---

## Phase 3 — MFA Registration & Conditional Access

**Goal:** roll out MFA the way a real organization does — register users first, pilot second, enforce last. **Requires P1 (or trial) for Conditional Access.** Without P1, complete the MFA registration steps under security defaults and document the policies you *would* create.

### Steps

1. **Baseline:** confirm **security defaults** state in the tenant and note it — you will disable security defaults only when your first CA policy is ready to replace them, never before.
2. **MFA registration:** enable the registration campaign (or simply require it via policy in the next steps) and walk two fictional users through registering the Microsoft Authenticator app using your own test devices/accounts. Note what a help desk tech would say to a user who is stuck — that script is interview material.
3. **Create Conditional Access policies in REPORT-ONLY mode:**
   - **CA-01 Require MFA — Admins:** directory roles targeted; grant = require MFA.
   - **CA-02 Require MFA — All users (pilot):** include only the pilot group (SG-IT-Staff + SG-Support-Leads); grant = require MFA.
   - **CA-03 Block legacy authentication:** all users; block Exchange ActiveSync / other legacy clients.
   - **Every policy:** exclude both break-glass accounts. No exceptions, no policy ships without the exclusion.
4. **Watch report-only results** in the sign-in logs for several sign-ins (Phase 6 skills): which sign-ins *would* have been blocked or challenged?
5. **Promote CA-02** to ON for the pilot group only. Sign in as a pilot user and a non-pilot user; confirm the behavior differs exactly as designed.
6. **SSO concepts checkpoint:** in Enterprise Applications, open one app and review how SSO (SAML/OIDC) assignment works — users/groups assigned, sign-on method. You do not need a third-party app to learn the screens; note in your summary how you would onboard a new SaaS app: register app → configure SAML/OIDC → assign by group → test with a pilot user.

**Evidence:** policy summary table (name, state, include/exclude), report-only findings, pilot test results.

---

## Phase 4 — Joiner / Mover / Leaver Lifecycle Exercise

**Goal:** run the full identity lifecycle using the [JML workflows](jml-workflows.md). This is the single most interview-relevant phase.

### Scenario A — Joiner
A new Support Agent ("Sam Okafor" — create fresh, not in the CSV) is hired.
1. Complete an [access request](../templates/access-request-template.md) as the hiring manager.
2. Create the account (script or portal), set department/title/manager.
3. Add to SG-Support-Staff + SG-All-Staff. No directory role.
4. Verify: sign in as Sam, confirm app access matches the role matrix — and confirm Sam can**not** open the Finance site.

### Scenario B — Mover
Sam is promoted to Support Lead.
1. New access request with manager approval.
2. Move groups: remove SG-Support-Staff, add SG-Support-Leads.
3. Assign Helpdesk Administrator role (time-boxed note if no PIM).
4. Verify the new rights work (password reset on a non-admin test user) and the old group's access is gone.

### Scenario C — Leaver
Sam leaves the company.
1. Disable the account **first** (block sign-in), revoke sessions/tokens.
2. Remove all group memberships and directory roles.
3. After the lab's defined retention note (see workflows doc), delete the account or leave disabled per your documented decision — and write down *why*.
4. Verify: sign-in attempt fails; Sam appears in no group memberships; the audit log shows your actions.

**Evidence:** three completed access-request forms, before/after membership exports, verification notes per scenario.

---

## Phase 5 — Access Review

**Goal:** prove that access granted in Phases 2–4 is still appropriate — and remove what isn't.

### Path A — Entra ID Governance access reviews (P2 / ID Governance or trial)
1. Create an access review for SG-Finance-Staff and SG-Support-Leads membership: reviewers = the department managers (Mira/Lena/Grace accounts), duration 7 days (lab-shortened), auto-apply results ON.
2. Sign in as a reviewer, approve/deny with justification. Deliberately **deny one membership** (move a user out of scope first if needed) to prove removal works.
3. Let the review complete; confirm the denied user was removed automatically.

### Path B — Manual fallback (no P2)
1. Export group memberships (portal or Graph).
2. Fill in the [access review template](access-review-template.md) as the "reviewer" for each group: confirm or flag each member against the role matrix.
3. Remove flagged access yourself and record the action + date in the template's sign-off section.

**Concepts this teaches:** access certification, reviewer accountability, auto-remediation vs. manual cleanup, and why reviews exist (privilege creep — movers who keep old access).

**Evidence:** completed review (portal screenshot or filled template), the removal it caused, sign-off.

---

## Phase 6 — Sign-In & Audit Log Review

**Goal:** read the logs your lab has been generating and answer analyst questions from them.

### Steps
1. **Sign-in logs:** filter to (a) failures — find your deliberate failed leaver sign-in from Phase 4; (b) one fictional user — trace a day of their sign-ins; (c) Conditional Access tab on a pilot sign-in — which policies applied, which were report-only, what the result would have been.
2. **Audit logs:** find your own admin actions — user created, group member added, role assigned, account disabled. Confirm the Phase 4 leaver actions are all present, in order.
3. **Write a one-page log review summary:** 3 findings, 1 thing that surprised you, 1 monitoring habit you would keep in a real job (e.g., daily failed-sign-in check, alert on break-glass sign-in).
4. **Break-glass check:** confirm zero break-glass sign-ins occurred — or if you tested one (quarterly test per policy), that it is documented.

**Note on retention:** sign-in/audit log history and export options depend on license level; in a free tenant, work with what is visible and note the limit rather than working around it.

**Evidence:** the written summary, 2–3 redacted log screenshots (no real IPs — lab IPs redacted before publishing).

---

## Phase 7 (Optional) — On-Prem Active Directory DS in a VM

**Goal:** understand what Entra ID replaced — and what many employers still run in hybrid.

### Steps
1. Download a **Windows Server evaluation** ISO from Microsoft's Evaluation Center (evaluation terms and duration are stated there — check them; do not reuse the VM past the evaluation period).
2. Build a VM on your own hardware (Hyper-V/VirtualBox): 2 vCPU / 4–8 GB RAM is enough for a lab DC. Host-only/internal network — this VM never touches your home LAN as a real DC.
3. Install AD DS, promote to a new forest (`lab.local`-style fictional domain), create OUs mirroring the lab company departments, recreate a few lab users, and organize them with groups that mirror the Entra security groups.
4. Practice GPO basics: password policy, account lockout policy, a drive-mapping or desktop restriction GPO linked to one OU — then verify with `gpupdate` / `gpresult` from a joined workstation VM if you build one.
5. Set NTFS/share permissions by **group** (AGDLP pattern: Accounts → Global groups → Domain Local groups → Permissions) on a test folder.

### Entra ID vs. AD DS — what to notice

| | Active Directory DS | Microsoft Entra ID |
|---|---|---|
| Core object model | OUs, domains, forests, GPOs | Tenants, groups, roles, CA policies |
| Access control | Group membership + NTFS/ACLs, Kerberos/NTLM | Group assignment + Conditional Access, OAuth/SAML/OIDC |
| Policy engine | Group Policy (device/user config) | Conditional Access + Intune (access & device signals) |
| Lifecycle | Scripts/manual, HR-driven process | JML workflows, dynamic groups, governance features |
| Where you meet it | Hybrid/legacy estates, file/print, GPO shops | Cloud-first and hybrid orgs; most IAM postings |

**Evidence:** OU structure screenshot (fictional domain), GPO summary, your written comparison notes.

---

## Finish Line

When all phases are checked off with evidence, update this guide's status line and the README phase list, and write a short retrospective: what broke, what the logs taught you, and what you would automate next (dynamic groups, lifecycle workflows, PIM) with a P2 license and more time.
