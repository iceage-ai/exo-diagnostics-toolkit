param(
  [Parameter(Mandatory=$true)] [string]$Sender,
  [Parameter(Mandatory=$true)] [string]$Recipient,
  [int]$Hours = 24,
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

$start = (Get-Date).AddHours(-1 * $Hours)
$end   = Get-Date

Write-Host "[+] Affected user: $AffectedUser <$AffectedUserEmail>" -ForegroundColor Yellow
Write-Host "[+] Running Message Trace from $start to $end" -ForegroundColor Cyan
$trace = Get-MessageTrace -StartDate $start -EndDate $end -SenderAddress $Sender -RecipientAddress $Recipient -PageSize 5000

if (-not $trace) {
  Write-Warning "No messages found between $Sender and $Recipient in last $Hours hours."
  return
}

$trace | Sort-Object Received -Descending | Select-Object `
  Received, SenderAddress, RecipientAddress, Subject, Status, MessageId | Format-Table -AutoSize

Write-Host "`n[+] Fetching details for latest messages" -ForegroundColor Cyan
$detail = foreach ($msg in ($trace | Select-Object -First 10)) {
  Get-MessageTraceDetail -MessageTraceId $msg.MessageTraceId -RecipientAddress $msg.RecipientAddress |
    Select-Object Date, Event, Action, Detail, Data
}

$detail | Format-Table -AutoSize

$out = "mailflow-diagnostic-$((Get-Date).ToString('yyyyMMdd-HHmmss')).csv"
$trace |
  Select-Object *, @{Name='AffectedUser';Expression={$AffectedUser}}, @{Name='AffectedUserEmail';Expression={$AffectedUserEmail}} |
  Export-Csv -Path $out -NoTypeInformation -Encoding UTF8

Write-Host "[+] Exported trace summary to $out" -ForegroundColor Green
