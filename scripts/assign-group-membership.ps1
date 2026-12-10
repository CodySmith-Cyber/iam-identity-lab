<#
.SYNOPSIS
    Creates the IAM lab security groups and assigns fictional users to them from data/lab-users.csv.

.DESCRIPTION
    Reads the lab user CSV, connects to Microsoft Graph, ensures every security group named in the
    CSV exists (plus the baseline SG-All-Staff group), and adds each user to their primary group
    and to SG-All-Staff. Run create-lab-users.ps1 first.

    SAFETY: Lab tenant and fictional users only. The script prompts for an exact confirmation
    phrase before changing anything, refuses to run against the placeholder tenant domain,
    and skips groups/memberships that already exist (safe to re-run).

.PARAMETER TenantDomain
    The default domain of YOUR lab tenant, used to derive user UPNs. Replace the placeholder;
    do not commit your real tenant domain.

.PARAMETER CsvPath
    Path to the lab users CSV. Defaults to ..\data\lab-users.csv relative to this script.

.EXAMPLE
    .\assign-group-membership.ps1 -TenantDomain "contosolab.onmicrosoft.com"

.NOTES
    Author : Cody Smith (personal IAM lab project)
    Requires: Microsoft Graph PowerShell SDK (Install-Module Microsoft.Graph)
    Scopes  : Group.ReadWrite.All, User.Read.All, Directory.ReadWrite.All
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TenantDomain = "<your-lab-tenant>.onmicrosoft.com",

    [Parameter(Mandatory = $false)]
    [string]$CsvPath = (Join-Path $PSScriptRoot "..\data\lab-users.csv")
)

# --- Guards -------------------------------------------------------------------
if ($TenantDomain -like "*<*" -or $TenantDomain -like "*>*") {
    throw "TenantDomain is still the placeholder. Pass YOUR LAB tenant domain, e.g. -TenantDomain 'contosolab.onmicrosoft.com'."
}
if (-not (Test-Path $CsvPath)) {
    throw "CSV not found at '$CsvPath'."
}

$confirmation = Read-Host "This will CREATE groups and ASSIGN memberships in tenant '$TenantDomain'. Type ASSIGN-GROUPS to continue"
if ($confirmation -ne "ASSIGN-GROUPS") {
    Write-Host "Cancelled - no changes made." -ForegroundColor Yellow
    return
}

# --- Modules & connection -----------------------------------------------------
Import-Module Microsoft.Graph.Groups -ErrorAction Stop
Import-Module Microsoft.Graph.Users -ErrorAction Stop

Connect-MgGraph -Scopes "Group.ReadWrite.All", "User.Read.All", "Directory.ReadWrite.All" -NoWelcome
$context = Get-MgContext
Write-Host "Connected as $($context.Account) - Tenant: $($context.TenantId)" -ForegroundColor Cyan

# --- Helpers ------------------------------------------------------------------
function Get-UpnLocalPart {
    param([string]$FirstName, [string]$LastName)
    return (($FirstName + "." + $LastName).ToLower() -replace "[^a-z0-9.]", "")
}

function Get-OrCreateLabGroup {
    param([Parameter(Mandatory = $true)][string]$DisplayName)

    $group = Get-MgGroup -Filter "displayName eq '$DisplayName'" -ConsistencyLevel eventual |
        Select-Object -First 1

    if ($group) {
        Write-Host "GROUP EXISTS: $DisplayName" -ForegroundColor DarkGray
        return $group
    }

    $mailNickname = ($DisplayName -replace "[^a-zA-Z0-9]", "")
    $newGroup = New-MgGroup -DisplayName $DisplayName `
        -Description "IAM lab security group (fictional lab company)" `
        -MailEnabled:$false `
        -MailNickname $mailNickname `
        -SecurityEnabled:$true `
        -GroupTypes @()
    Write-Host "GROUP CREATED: $DisplayName" -ForegroundColor Green
    return $newGroup
}

function Add-LabGroupMember {
    param(
        [Parameter(Mandatory = $true)]$Group,
        [Parameter(Mandatory = $true)]$User
    )

    $members = Get-MgGroupMember -GroupId $Group.Id -All
    if ($members.Id -contains $User.Id) {
        Write-Host "  MEMBER EXISTS: $($User.DisplayName) in $($Group.DisplayName)" -ForegroundColor DarkGray
        return
    }

    New-MgGroupMember -GroupId $Group.Id -DirectoryObjectId $User.Id
    Write-Host "  MEMBER ADDED:  $($User.DisplayName) -> $($Group.DisplayName)" -ForegroundColor Green
}

# --- Ensure groups exist ------------------------------------------------------
$users = Import-Csv $CsvPath
$groupNames = @($users.PrimaryGroup | Sort-Object -Unique) + "SG-All-Staff"

$groups = @{}
foreach ($name in $groupNames) {
    $groups[$name] = Get-OrCreateLabGroup -DisplayName $name
}

# --- Assign memberships -------------------------------------------------------
foreach ($row in $users) {
    $upn = "$(Get-UpnLocalPart -FirstName $row.FirstName -LastName $row.LastName)@$TenantDomain"

    $user = $null
    try { $user = Get-MgUser -UserId $upn -ErrorAction Stop } catch { $user = $null }
    if (-not $user) {
        Write-Warning "User not found (run create-lab-users.ps1 first): $upn"
        continue
    }

    Add-LabGroupMember -Group $groups[$row.PrimaryGroup] -User $user
    Add-LabGroupMember -Group $groups["SG-All-Staff"] -User $user
}

Write-Host "`nDone. Groups: $($groupNames.Count). Users processed: $($users.Count)." -ForegroundColor Cyan
