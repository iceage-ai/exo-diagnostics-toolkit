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

Write-Host "[+] Mailbox health check: $Mailbox" -ForegroundColor Cyan
Write-Host "[+] Affected user: $AffectedUser <$AffectedUserEmail>" -ForegroundColor Yellow

$mbx = Get-EXOMailbox -Identity $Mailbox -Properties ProhibitSendQuota,ProhibitSendReceiveQuota,IssueWarningQuota,RecipientTypeDetails,WhenCreated
$stats = Get-EXOMailboxStatistics -Identity $Mailbox

$result = [PSCustomObject]@{
  AffectedUser             = $AffectedUser
  AffectedUserEmail        = $AffectedUserEmail
  Mailbox                  = $Mailbox
  Type                     = $mbx.RecipientTypeDetails
  Created                  = $mbx.WhenCreated
  TotalItemSize            = $stats.TotalItemSize
  ItemCount                = $stats.ItemCount
  LastLogonTime            = $stats.LastLogonTime
  LastInteractionTime      = $stats.LastInteractionTime
  DeletedItemCount         = $stats.DeletedItemCount
  ProhibitSendQuota        = $mbx.ProhibitSendQuota
  ProhibitSendReceiveQuota = $mbx.ProhibitSendReceiveQuota
  IssueWarningQuota        = $mbx.IssueWarningQuota
}

$result | Format-List

$out = "mailbox-health-$((Get-Date).ToString('yyyyMMdd-HHmmss')).csv"
$result | Export-Csv -Path $out -NoTypeInformation -Encoding UTF8
Write-Host "[+] Exported mailbox summary to $out" -ForegroundColor Green

Write-Host "`n[+] Mailbox folder health (Top 10 by size)" -ForegroundColor Cyan
Get-EXOMailboxFolderStatistics -Identity $Mailbox |
  Sort-Object FolderAndSubfolderSize -Descending |
  Select-Object -First 10 Name,FolderType,ItemsInFolder,FolderAndSubfolderSize |
  Format-Table -AutoSize
