#!/usr/bin/env bash
set -euo pipefail

REPO_OWNER="${1:-iceage-ai}"
REPO_NAME="${2:-exo-diagnostics-toolkit}"
DESCRIPTION="${3:-Exchange Online + Microsoft 365 diagnostics toolkit (Mailflow, Mailbox, Calendar, Connectivity).}"

if ! command -v gh >/dev/null 2>&1; then
  echo "gh CLI not found. Install it first: sudo apt install gh"
  exit 1
fi

cd "$(dirname "$0")/.."

if [[ ! -d .git ]]; then
  git init
  git add .
  git commit -m "feat: initial EXO diagnostics toolkit"
fi

if gh repo view "$REPO_OWNER/$REPO_NAME" >/dev/null 2>&1; then
  echo "Repo exists: $REPO_OWNER/$REPO_NAME"
else
  gh repo create "$REPO_OWNER/$REPO_NAME" --public --description "$DESCRIPTION" --source . --push
fi

gh repo edit "$REPO_OWNER/$REPO_NAME" --add-topic exchange-online --add-topic microsoft-365 --add-topic powershell --add-topic bash --add-topic diagnostics --add-topic mailflow

echo "Published: https://github.com/$REPO_OWNER/$REPO_NAME"
