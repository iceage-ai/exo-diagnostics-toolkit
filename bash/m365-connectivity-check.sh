#!/usr/bin/env bash
set -euo pipefail

TENANT="${1:-}"
if [[ -z "$TENANT" ]]; then
  echo "Usage: $0 <tenant-domain>   # example: contoso.onmicrosoft.com"
  exit 1
fi

echo "[+] DNS checks"
for host in \
  "autodiscover.${TENANT}" \
  "outlook.office365.com" \
  "smtp.office365.com"; do
  echo "--- $host"
  dig +short "$host" || true
  echo
 done

echo "[+] HTTPS connectivity checks"
for url in \
  "https://outlook.office365.com" \
  "https://autodiscover-s.outlook.com/autodiscover/autodiscover.json/v1.0/test@${TENANT}?Protocol=Autodiscoverv1" \
  "https://graph.microsoft.com/v1.0/$metadata"; do
  echo "--- $url"
  curl -sS -o /dev/null -w "HTTP %{http_code} | DNS %{remote_ip} | TLS %{ssl_verify_result} | Time %{time_total}s\n" "$url" || true
 done

echo "[+] SMTP STARTTLS probe"
if command -v openssl >/dev/null 2>&1; then
  echo | openssl s_client -starttls smtp -crlf -connect smtp.office365.com:587 2>/dev/null | grep -E "subject=|issuer=|Verify return code" || true
else
  echo "openssl not installed"
fi

echo "[+] Done"
