# EXO Diagnostics Toolkit

Practical scripts for Exchange Online / Microsoft 365 troubleshooting.

## Included scripts

### PowerShell
- `powershell/mailflow-diagnostic.ps1`
  - Message trace + detail extraction for sender/recipient path issues.
  - Supports optional metadata: `-AffectedUser` and `-AffectedUserEmail`.
- `powershell/mailbox-health-check.ps1`
  - Mailbox size, quotas, activity timestamps, top folders by size.
  - Supports optional metadata: `-AffectedUser` and `-AffectedUserEmail`.
- `powershell/calendar-health-check.ps1`
  - Calendar permissions, delegate checks, sharing/processing configuration.
  - Supports optional metadata: `-AffectedUser` and `-AffectedUserEmail`.

### Bash
- `bash/m365-connectivity-check.sh`
  - DNS + HTTPS + SMTP STARTTLS probes for M365 endpoint connectivity.

## Quick start

### 1) Requirements
- PowerShell 7+
- Module: `ExchangeOnlineManagement`
- Optional: `dig`, `curl`, `openssl` (for bash script)

### 2) Example usage

```powershell
# Connect once
Connect-ExchangeOnline

# Mail flow diagnostic
./powershell/mailflow-diagnostic.ps1 -Sender sender@contoso.com -Recipient user@contoso.com -Hours 24 -AffectedUser "Any User" -AffectedUserEmail "any.user@contoso.com"

# Mailbox health
./powershell/mailbox-health-check.ps1 -Mailbox user@contoso.com -AffectedUser "Any User" -AffectedUserEmail "any.user@contoso.com"

# Calendar health
./powershell/calendar-health-check.ps1 -Mailbox user@contoso.com -AffectedUser "Any User" -AffectedUserEmail "any.user@contoso.com"
```

```bash
./bash/m365-connectivity-check.sh contoso.onmicrosoft.com
```

## Notes
- Output is intended for triage and first-response diagnostics.
- You can add tenant-specific checks (transport rules, connectors, anti-spam policy snapshots) as next iteration.
