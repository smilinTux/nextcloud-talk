#!/bin/bash

# Configuration
NC_USER="chefboyrdave2.1"
NC_PASS="6Xccz-LGPK5-RRPge-Q9XMw-HtpeX"
NC_URL="https://skhub.skstack01.gentistrust.com"
NC_TOKEN="ipxwiuj9"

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
