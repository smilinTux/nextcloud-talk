#!/bin/bash

# Nextcloud Talk Polling Script
# Polls for new messages since the last read message ID

# Configuration
NC_USER="lumina"
[ -f ~/.config/nextcloud/talk.env ] && source ~/.config/nextcloud/talk.env  # NC_PASS sourced here (rotate at skhub)
NC_URL="${NC_URL:?set NC_URL to your Nextcloud address}"
NC_TOKEN="gmdktqrf"
NC_LAST_FILE="/home/cbrd21/.openclaw/nextcloud_talk_last_id"

# Get last message ID
if [ -f "$NC_LAST_FILE" ]; then
    LAST_ID=$(cat "$NC_LAST_FILE")
else
    LAST_ID=""
fi

# Build the API URL
API_URL="${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}"

# Add since parameter if we have a last ID
if [ -n "$LAST_ID" ]; then
    SINCE_PARAM="?since=$LAST_ID"
    API_URL="${API_URL}${SINCE_PARAM}"
fi

# Fetch new messages
RESPONSE=$(curl -s -X GET -u "${NC_USER}:${NC_PASS}" \
    -H "OCS-APIRequest: true" \
    "${API_URL}")

# Parse messages from response
echo "$RESPONSE" | grep -oP '(?<=<id>)[^<]+' | while read -r msg_id; do
    # Get the message text for this ID
    msg_text=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/message>/p" | sed -n '2p' | sed 's/^[ \t]*//;s/[ \t]*$//')
    
    # Get the actor display name
    actor_name=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/actorId>/p" | grep -oP '(?<=<actorDisplayName>)[^<]+' | head -1)
    
    # Skip if it's our own message
    if [[ "$actor_name" == "lumina" ]] || [[ "$actor_name" == "Lumina" ]]; then
        echo "$msg_id" > "$NC_LAST_FILE"
        continue
    fi
    
    # Print the message in a parseable format
    if [ -n "$msg_text" ]; then
        echo "=== NEW MESSAGE ==="
        echo "FROM: $actor_name"
        echo "ID: $msg_id"
        echo "TEXT: $msg_text"
        echo "==================="
        
        # Update last read ID
        echo "$msg_id" > "$NC_LAST_FILE"
    fi
done
