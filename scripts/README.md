# Scripts — Microsoft Graph PowerShell

Two scripts automate the repetitive parts of the lab: creating the fictional users and wiring up group membership. They are written for a **personal lab tenant only**.

## Prerequisites

- PowerShell 7 (or Windows PowerShell 5.1) on your admin machine
- Microsoft Graph PowerShell SDK:
  ```powershell
  Install-Module Microsoft.Graph -Scope CurrentUser
  ```
- An admin account in your **lab** tenant able to consent to these Graph scopes:
  `User.ReadWrite.All`, `Group.ReadWrite.All`, `Directory.ReadWrite.All`
- The lab data file: [`../data/lab-users.csv`](../data/lab-users.csv)

## Order of Operations

```powershell
# 1. Create the fictional users (Phase 1)
.\create-lab-users.ps1 -TenantDomain "<your-lab-tenant>.onmicrosoft.com"

# 2. Create groups and assign membership (Phase 2)
.\assign-group-membership.ps1 -TenantDomain "<your-lab-tenant>.onmicrosoft.com"
```

Replace the placeholder with **your own lab tenant's** default domain. Never commit your real tenant domain, tenant ID, or any generated password back to this repository.

## Safety Design (built into both scripts)

- **Confirmation prompt:** each script stops and requires you to type an exact phrase (`CREATE-LAB-USERS` / `ASSIGN-GROUPS`) before it changes anything.
- **Placeholder guard:** both scripts refuse to run while the tenant domain still contains the `<...>` placeholder.
- **Idempotent:** existing users and groups are detected and skipped, and existing memberships are not duplicated — safe to re-run after a partial failure.
- **Passwords:** `create-lab-users.ps1` generates a random password per user and prints it **to the console only**, once. Nothing is written to disk or to this repo. In the lab you sign in as each user yourself to test; in a real organization these would go through the employer's secure onboarding process — never a spreadsheet or a commit.
- **Scope:** the scripts only ever touch the fictional users/groups in the CSV. They do not modify Conditional Access, roles, or any tenant setting. (Directory role assignment is done manually in the portal in Phase 2 on purpose — so the clicks and the reasoning get learned, not scripted away.)

## What Each Script Does

| Script | Phase | Actions |
|---|---|---|
| `create-lab-users.ps1` | 1 | Creates each CSV user (UPN = `first.last@<tenant>`), sets department / job title / usage location, forces password change at first sign-in, then sets managers in a second pass |
| `assign-group-membership.ps1` | 2 | Creates any missing security groups from the CSV, adds every user to their primary group and to `SG-All-Staff` |
