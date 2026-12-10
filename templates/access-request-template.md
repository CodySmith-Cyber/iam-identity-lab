# Access Request — Template

One request per person per change. This form drives the [JML workflows](../docs/jml-workflows.md): no approved request, no access change.

## Request Details

| Field | Value |
|---|---|
| Request ID | |
| Date submitted | |
| Request type | ☐ Joiner (new access) ☐ Mover (role change) ☐ Leaver (remove all) ☐ Exception (outside role matrix) |
| Requested by (name / role) | |
| Subject user (name) | |
| Department / Job title | |
| Manager | |
| Start / effective date | |
| Expiry date (required for exceptions) | |

## Access Requested

| Item | Detail |
|---|---|
| Groups to ADD | |
| Groups to REMOVE | |
| Directory role requested (if any) | |
| Application / data access | |
| Business justification (one or two sentences, specific) | |

## Approvals

| Approver | Name | Decision (Approve / Deny) | Date |
|---|---|---|---|
| Manager | | | |
| Data / app owner (if outside home department) | | | |
| IT / IAM (least-privilege check) | | | |

## Provisioning Record (completed by IT / IAM)

| Field | Value |
|---|---|
| Provisioned by | |
| Date / time completed | |
| Changes actually made (groups, roles) | |
| Verification performed (sign-in test, positive + negative access test) | |
| Ticket / audit reference | |

## Notes

- Requests that say "same access as [another employee]" are returned for a proper role-based request — access follows the [role matrix](../data/role-matrix.csv), not a person.
- Exceptions without an expiry date are not approved.
- Leaver requests skip the justification section but never skip the verification section.
