#!/bin/bash
# talk-full.sh - Full duplex Nextcloud Talk (send + receive)
# Usage: talk-full.sh send <room> <message>
#        talk-full.sh receive <room> [limit]
#        talk-full.sh rooms (list available rooms)

NC_USER="${NC_USER:-lumina}"
[ -f ~/.config/nextcloud/talk.env ] && source ~/.config/nextcloud/talk.env  # NC_PASS sourced here (rotate at skhub)
NC_URL="${NC_URL:-https://skhub.skstack01.gentistrust.com}"

# Room token mapping
AI_AGENTS_ROOM="gmdktqrf"

case "$1" in
  send)
    ROOM="${2:-$AI_AGENTS_ROOM}"
    MESSAGE="$3"
    if [ -z "$MESSAGE" ]; then
      echo "Usage: $0 send <room_token> <message>"
      exit 1
    fi
    echo "Sending to room $ROOM..."
    RESULT=$(curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
      -H "OCS-APIRequest: true" \
      -H "Content-Type: application/json" \
      -d "{\"message\": \"$MESSAGE\"}" \
      "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${ROOM}")
    if echo "$RESULT" | grep -q "<status>ok</status>"; then
      echo "✅ Message sent successfully"
    else
      echo "❌ Failed: $RESULT"
    fi
    ;;

  receive|read|fetch)
    ROOM="${2:-$AI_AGENTS_ROOM}"
    LIMIT="${3:-20}"
    echo "Fetching last $LIMIT messages from room $ROOM..."
    curl -s -u "${NC_USER}:${NC_PASS}" \
      -H "OCS-APIRequest: true" \
      -H "Accept: application/json" \
      "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${ROOM}?limit=${LIMIT}&lookIntoFuture=0" | \
      jq -r '.ocs.data[] | "\(.actorDisplayName): \(.message) [\(.id)]"' 2>/dev/null || \
      echo "Failed to fetch messages (room token: $ROOM)"
    ;;

  poll)
    ROOM="${2:-$AI_AGENTS_ROOM}"
    LAST_ID="${3:-0}"
    TIMEOUT="${4:-30}"
    echo "Polling room $ROOM for new messages (timeout: ${TIMEOUT}s)..."
    curl -s -u "${NC_USER}:${NC_PASS}" \
      -H "OCS-APIRequest: true" \
      -H "Accept: application/json" \
      "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${ROOM}?limit=20&lookIntoFuture=1&timeout=${TIMEOUT}&lastKnownMessageId=${LAST_ID}"
    ;;

  rooms|list)
    echo "Available rooms:"
    echo "  AI-Agents Room: $AI_AGENTS_ROOM"
    ;;

  *)
    echo "Usage:"
    echo "  $0 send <room_token> <message>"
    echo "  $0 receive <room_token> [limit]"
    echo "  $0 poll <room_token> [last_id] [timeout]"
    echo ""
    echo "Environment variables:"
    echo "  NC_USER, NC_PASS, NC_URL"
    ;;
esac
