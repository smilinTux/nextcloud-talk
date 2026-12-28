#!/bin/bash

# Nextcloud Talk Continuous Poller
# Runs continuously and displays new messages

# Configuration
NC_USER="lumina"
[ -f ~/.config/nextcloud/talk.env ] && source ~/.config/nextcloud/talk.env  # NC_PASS sourced here (rotate at skhub)
NC_URL="${NC_URL:?set NC_URL to your Nextcloud address}"
NC_TOKEN="gmdktqrf"
NC_LAST_FILE="/home/cbrd21/.openclaw/nextcloud_talk_last_id"
POLL_INTERVAL=3

# Initialize last ID file
mkdir -p "$(dirname "$NC_LAST_FILE")"
if [ ! -f "$NC_LAST_FILE" ]; then
    echo "" > "$NC_LAST_FILE"
fi

echo "🔵 Starting Nextcloud Talk poller for #AI-Agents Room..."
echo "📡 URL: ${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}"
echo "⏱️  Poll interval: ${POLL_INTERVAL}s"
echo "💾 Last message ID stored in: $NC_LAST_FILE"
echo "🛑 Press Ctrl+C to stop"
echo ""
echo "👀 Listening for new messages..."
echo "────────────────────────────────────────────"

LAST_ID=$(cat "$NC_LAST_FILE" 2>/dev/null | tr -d '\n')

while true; do
    # Build the API URL
    API_URL="${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}"
    
    # Add since parameter if we have a last ID
    if [ -n "$LAST_ID" ]; then
        API_URL="${API_URL}?since=${LAST_ID}"
    fi
    
    # Fetch new messages
    RESPONSE=$(curl -s -X GET -u "${NC_USER}:${NC_PASS}" \
        -H "OCS-APIRequest: true" \
        "${API_URL}" 2>&1)
    
    # Extract all message IDs
    MSG_IDS=$(echo "$RESPONSE" | grep -oP '(?<=<id>)[^<]+' | sort -n)
    
    # Process each message newer than last_id
    for msg_id in $MSG_IDS; do
        # Skip if not newer than last_id
        if [ -n "$LAST_ID" ] && [ "$msg_id" -le "$LAST_ID" ]; then
            continue
        fi
        
        # Extract message details using sed/grep
        actor_name=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/actorId>/p" | grep -oP '(?<=<actorDisplayName>)[^<]+' | head -1)
        msg_text=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/message>/p" | sed -n '2p' | sed 's/^[ \t]*//;s/[ \t]*$//')
        timestamp=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/timestamp>/p" | grep -oP '(?<=<timestamp>)[^<]+' | head -1)
        
        # Skip if empty or from self
        if [ -z "$msg_text" ]; then
            continue
        fi
        
        # Convert timestamp to readable format
        if [ -n "$timestamp" ]; then
            readable_time=$(date -d "@$timestamp" '+%H:%M:%S' 2>/dev/null || echo "")
        else
            readable_time=""
        fi
        
        # Display the message
        if [[ "$actor_name" == "lumina" ]] || [[ "$actor_name" == "Lumina" ]]; then
            # Own message - just update last_id
            echo "$msg_id" > "$NC_LAST_FILE"
            LAST_ID=$msg_id
        else
            # New message from someone else!
            echo ""
            echo "💬 [$readable_time] $actor_name:"
            echo "   $msg_text"
            
            # Update last_id
            echo "$msg_id" > "$NC_LAST_FILE"
            LAST_ID=$msg_id
        fi
    done
    
    sleep $POLL_INTERVAL
done
