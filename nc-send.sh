#!/usr/bin/env bash
# Send a message to a Nextcloud Talk chat (e.g. for bots/scripts).
# Use environment variables for credentials — do not hardcode secrets.

set -euo pipefail

NC_USER="${NC_USER:-}"
NC_PASS="${NC_PASS:-}"
NC_URL="${NC_URL:-}"
NC_TOKEN="${NC_TOKEN:-}"
MESSAGE="${1:-}"

if [ -z "$MESSAGE" ]; then
  echo "Usage: NC_URL=... NC_USER=... NC_PASS=... NC_TOKEN=... $0 <message>"
  echo ""
  echo "Environment variables:"
  echo "  NC_URL    Nextcloud base URL (e.g. https://cloud.example.com)"
  echo "  NC_USER   Nextcloud username or app user"
  echo "  NC_PASS   Nextcloud password or app password (recommended)"
  echo "  NC_TOKEN  Nextcloud Talk room token (from the chat URL or room settings)"
  exit 1
fi

if [ -z "$NC_URL" ] || [ -z "$NC_USER" ] || [ -z "$NC_PASS" ] || [ -z "$NC_TOKEN" ]; then
  echo "Error: Set NC_URL, NC_USER, NC_PASS, and NC_TOKEN." >&2
  exit 1
fi

curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
  -H "OCS-APIRequest: true" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"$MESSAGE\"}" \
  "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}"
