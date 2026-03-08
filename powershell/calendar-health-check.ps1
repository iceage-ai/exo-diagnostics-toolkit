param(
  [Parameter(Mandatory=$true)] [string]$Mailbox,
  [string]$AffectedUser = 'N/A',
  [string]$AffectedUserEmail = 'N/A',
  [switch]$Connect
)

$ErrorActionPreference = 'Stop'

if ($Connect) {
  if (-not (Get-Module -ListAvailable ExchangeOnlineManagement)) {
    throw 'ExchangeOnlineManagement module is required. Install-Module ExchangeOnlineManagement -Scope CurrentUser'
  }
  Connect-ExchangeOnline -ShowBanner:$false
}

$identity = "${Mailbox}:\Calendar"
Write-Host "[+] Calendar diagnostics for $identity" -ForegroundColor Cyan
Write-Host "[+] Affected user: $AffectedUser <$AffectedUserEmail>" -ForegroundColor Yellow

Write-Host "`n[+] Folder permissions" -ForegroundColor Cyan
$perms = Get-MailboxFolderPermission -Identity $identity |
  Select-Object User,AccessRights,SharingPermissionFlags
$perms | Format-Table -AutoSize

Write-Host "`n[+] Delegate setup" -ForegroundColor Cyan
$delegate = Get-Mailbox -Identity $Mailbox | Select-Object DisplayName,GrantSendOnBehalfTo
$delegate | Format-List

Write-Host "`n[+] Calendar processing (resource-related if applicable)" -ForegroundColor Cyan
$processing = $null
try {
  $processing = Get-CalendarProcessing -Identity $Mailbox | Select-Object AutomateProcessing,AllowConflicts,BookingWindowInDays,MaximumDurationInMinutes
  $processing | Format-List
} catch {
  Write-Warning "CalendarProcessing not available for this mailbox type."
}

Write-Host "`n[+] Organization sharing relationships" -ForegroundColor Cyan
$sharing = Get-SharingPolicy | Select-Object Name,Domains
$sharing | Format-Table -AutoSize

$out = "calendar-health-$((Get-Date).ToString('yyyyMMdd-HHmmss')).json"
[PSCustomObject]@{
  AffectedUser      = $AffectedUser
  AffectedUserEmail = $AffectedUserEmail
  Mailbox           = $Mailbox
  Permissions       = $perms
  Delegate          = $delegate
  Processing        = $processing
  SharingPolicies   = $sharing
} | ConvertTo-Json -Depth 6 | Out-File -FilePath $out -Encoding utf8

Write-Host "[+] Exported calendar summary to $out" -ForegroundColor Green
