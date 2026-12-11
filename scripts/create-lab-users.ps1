<#
.SYNOPSIS
    Creates the fictional IAM lab users from data/lab-users.csv in a LAB Microsoft Entra ID tenant.

.DESCRIPTION
    Reads the lab user CSV, connects to Microsoft Graph, and creates one user per row.
    UPNs are derived as first.last@<TenantDomain>. A random one-time password is generated
    per user and written to the CONSOLE ONLY - it is never saved to disk or committed to source control.
    Managers are assigned in a second pass, after all users exist.

    SAFETY: This script is for a personal lab tenant with fictional users only.
    It prompts for an exact confirmation phrase before making any change, refuses to run
    against the placeholder tenant domain, and skips users that already exist.

.PARAMETER TenantDomain
    The default domain of YOUR lab tenant, e.g. contosolab.onmicrosoft.com.
    The default value is an intentional placeholder - replace it. Do not commit your real tenant domain.

.PARAMETER CsvPath
    Path to the lab users CSV. Defaults to ..\data\lab-users.csv relative to this script.

.EXAMPLE
    .\create-lab-users.ps1 -TenantDomain "contosolab.onmicrosoft.com"

.NOTES
    Author : Cody Smith (personal IAM lab project)
    Requires: Microsoft Graph PowerShell SDK (Install-Module Microsoft.Graph)
    Scopes  : User.ReadWrite.All, Group.ReadWrite.All, Directory.ReadWrite.All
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

$confirmation = Read-Host "This will CREATE fictional lab users in tenant '$TenantDomain'. Type CREATE-LAB-USERS to continue"
if ($confirmation -ne "CREATE-LAB-USERS") {
    Write-Host "Cancelled - no changes made." -ForegroundColor Yellow
    return
}

# --- Modules & connection -----------------------------------------------------
Import-Module Microsoft.Graph.Users -ErrorAction Stop
Import-Module Microsoft.Graph.Users.Actions -ErrorAction Stop

Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All", "Directory.ReadWrite.All" -NoWelcome
$context = Get-MgContext
Write-Host "Connected as $($context.Account) - Tenant: $($context.TenantId)" -ForegroundColor Cyan

# --- Helpers ------------------------------------------------------------------
function New-LabPassword {
    # Random 18-character password with upper, lower, digit, and symbol characters.
    $upper   = 'ABCDEFGHJKLMNPQRSTUVWXYZ'.ToCharArray()
    $lower   = 'abcdefghijkmnpqrstuvwxyz'.ToCharArray()
    $digits  = '23456789'.ToCharArray()
    $symbols = '!@#$%^&*'.ToCharArray()
    $all     = $upper + $lower + $digits + $symbols

    $chars = @(
        ($upper   | Get-Random)
        ($lower   | Get-Random)
        ($digits  | Get-Random)
        ($symbols | Get-Random)
    )
    1..14 | ForEach-Object { $chars += ($all | Get-Random) }
    return -join ($chars | Get-Random -Count $chars.Count)
}

function Get-UpnLocalPart {
    param([string]$FirstName, [string]$LastName)
    return (($FirstName + "." + $LastName).ToLower() -replace "[^a-z0-9.]", "")
}

# --- Pass 1: create users -----------------------------------------------------
$users = Import-Csv $CsvPath
$created = @()

foreach ($row in $users) {
    $upn = "$(Get-UpnLocalPart -FirstName $row.FirstName -LastName $row.LastName)@$TenantDomain"

    $existing = $null
    try { $existing = Get-MgUser -UserId $upn -ErrorAction Stop } catch { $existing = $null }
    if ($existing) {
        Write-Host "SKIP (already exists): $upn" -ForegroundColor DarkGray
        $created += [PSCustomObject]@{ DisplayName = $row.DisplayName; UserPrincipalName = $upn; Id = $existing.Id }
        continue
    }

    $password = New-LabPassword
    try {
        $newUser = New-MgUser -AccountEnabled:$true `
            -DisplayName $row.DisplayName `
            -UserPrincipalName $upn `
            -MailNickname (Get-UpnLocalPart -FirstName $row.FirstName -LastName $row.LastName) `
            -Department $row.Department `
            -JobTitle $row.JobTitle `
            -UsageLocation "US" `
            -PasswordProfile @{ Password = $password; ForceChangePasswordNextSignIn = $true }

        # One-time password is shown on the console ONLY for immediate lab sign-in testing.
        Write-Host "CREATED: $($row.DisplayName) <$upn>" -ForegroundColor Green
        Write-Host "         One-time password (console only - do not save or commit): $password" -ForegroundColor Magenta
        $created += [PSCustomObject]@{ DisplayName = $row.DisplayName; UserPrincipalName = $upn; Id = $newUser.Id }
    }
    catch {
        Write-Warning "FAILED to create $upn : $($_.Exception.Message)"
    }
}

# --- Pass 2: assign managers --------------------------------------------------
foreach ($row in $users) {
    if ([string]::IsNullOrWhiteSpace($row.ManagerDisplayName)) { continue }

    $user    = $created | Where-Object { $_.DisplayName -eq $row.DisplayName } | Select-Object -First 1
    $manager = $created | Where-Object { $_.DisplayName -eq $row.ManagerDisplayName } | Select-Object -First 1
    if (-not $user -or -not $manager) {
        Write-Warning "Manager assignment skipped for $($row.DisplayName) - user or manager not found."
        continue
    }

    try {
        # Uses Invoke-MgGraphRequest directly: the Update-MgUserManagerByRef cmdlet lives in a
        # submodule that is not always loaded, which caused "cmdlet not recognized" failures
        # in the first live run (Dec 10, 2026). The raw Graph call only needs the core SDK.
        Invoke-MgGraphRequest -Method PUT `
            -Uri "https://graph.microsoft.com/v1.0/users/$($user.Id)/manager/`$ref" `
            -Body (@{ "@odata.id" = "https://graph.microsoft.com/v1.0/users/$($manager.Id)" } | ConvertTo-Json) `
            -ContentType "application/json"
        Write-Host "MANAGER SET: $($row.DisplayName) -> $($row.ManagerDisplayName)"
    }
    catch {
        Write-Warning "FAILED manager assignment for $($row.DisplayName): $($_.Exception.Message)"
    }
}

Write-Host "`nDone. Users processed: $($created.Count). Reminder: the one-time passwords above exist only in this console output." -ForegroundColor Cyan
