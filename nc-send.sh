#!/bin/bash

# Configuration
NC_USER="lumina"
[ -f ~/.config/nextcloud/talk.env ] && source ~/.config/nextcloud/talk.env  # NC_PASS sourced here (rotate at skhub)
NC_URL="${NC_URL:?set NC_URL to your Nextcloud address}"
# AI-Agents Room token for Lumina-genmgr1001 communication
NC_TOKEN="gmdktqrf"

MESSAGE="$1"

if [ -z "$MESSAGE" ]; then
  echo "Usage: $0 <message>"
  exit 1
fi

# Send message
curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
  -H "OCS-APIRequest: true" \
  -H "Content-Type: application/json" \
  -d "{\"message\": \"$MESSAGE\"}" \
  "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}"
