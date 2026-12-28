#!/bin/bash

# Nextcloud Talk Conversation Helper
# Usage: ./talk.sh <send|receive|chat>

NC_USER="lumina"
[ -f ~/.config/nextcloud/talk.env ] && source ~/.config/nextcloud/talk.env  # NC_PASS sourced here (rotate at skhub)
NC_URL="${NC_URL:?set NC_URL to your Nextcloud address}"
NC_TOKEN="gmdktqrf"

case "$1" in
    "send"|"s")
        shift
        MESSAGE="$*"
        if [ -z "$MESSAGE" ]; then
            echo "Usage: $0 send <message>"
            echo "Example: $0 send Hello Chef!"
            exit 1
        fi
        echo "📤 Sending: $MESSAGE"
        RESULT=$(curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
            -H "OCS-APIRequest: true" \
            -H "Content-Type: application/json" \
            -d "{\"message\": \"$MESSAGE\"}" \
            "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}")
        
        if echo "$RESULT" | grep -q "<status>ok</status>"; then
            echo "✅ Message sent to #AI-Agents Room!"
        else
            echo "❌ Failed to send message"
            echo "$RESULT"
        fi
        ;;
        
    "receive"|"r"|"poll")
        echo "🔵 Checking for new messages in #AI-Agents Room..."
        echo "────────────────────────────────────────────"
        
        API_URL="${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}"
        
        # Get all messages
        RESPONSE=$(curl -s -X GET -u "${NC_USER}:${NC_PASS}" \
            -H "OCS-APIRequest: true" \
            "${API_URL}")
        
        # Get message IDs (newest first)
        MSG_IDS=$(echo "$RESPONSE" | grep -oP '(?<=<id>)[^<]+' | sort -rn)
        
        COUNT=0
        for msg_id in $MSG_IDS; do
            # Extract details
            actor_name=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/actorId>/p" | grep -oP '(?<=<actorDisplayName>)[^<]+' | head -1)
            msg_text=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/message>/p" | sed -n '2p' | sed 's/^[ \t]*//;s/[ \t]*$//')
            
            if [ -n "$msg_text" ] && [[ "$actor_name" != "lumina" ]] && [[ "$actor_name" != "Lumina" ]]; then
                timestamp=$(echo "$RESPONSE" | sed -n "/<id>$msg_id<\/id>/,/<\/timestamp>/p" | grep -oP '(?<=<timestamp>)[^<]+' | head -1)
                if [ -n "$timestamp" ]; then
                    readable_time=$(date -d "@$timestamp" '+%H:%M:%S' 2>/dev/null || echo "")
                fi
                echo ""
                echo "💬 [$readable_time] $actor_name:"
                echo "   $msg_text"
                COUNT=$((COUNT + 1))
            fi
        done
        
        if [ $COUNT -eq 0 ]; then
            echo "No new messages (or all messages are from lumina)"
        else
            echo ""
            echo "────────────────────────────────────────────"
            echo "📊 Found $COUNT new message(s)"
        fi
        ;;
        
    "chat"|"c")
        echo "🟣 Nextcloud Talk - Two-way Chat Mode"
        echo "Commands: /send <message> to send, /exit to quit"
        echo "────────────────────────────────────────────"
        while true; do
            echo -n "💬 > "
            read -r input
            
            if [[ "$input" == "/exit" ]] || [[ "$input" == "/quit" ]]; then
                echo "👋 Chat ended"
                break
            fi
            
            if [[ "$input" == "/send "* ]]; then
                MESSAGE="${input:/send }"
                RESULT=$(curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
                    -H "OCS-APIRequest: true" \
                    -H "Content-Type: application/json" \
                    -d "{\"message\": \"$MESSAGE\"}" \
                    "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}")
                
                if echo "$RESULT" | grep -q "<status>ok</status>"; then
                    echo "✅ Sent: $MESSAGE"
                else
                    echo "❌ Failed to send"
                fi
            else
                echo "Unknown command. Use /send <message> or /exit"
            fi
        done
        ;;
        
    "test")
        echo "🧪 Testing Nextcloud Talk Connection..."
        echo "────────────────────────────────────────────"
        
        # Test 1: Basic connection
        echo "📡 Testing API endpoint..."
        TEST_RESP=$(curl -s -X GET -u "${NC_USER}:${NC_PASS}" \
            -H "OCS-APIRequest: true" \
            "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}")
        
        if echo "$TEST_RESP" | grep -q "<status>ok</status>"; then
            echo "✅ API connection: OK"
        else
            echo "❌ API connection: FAILED"
            echo "$TEST_RESP"
        fi
        
        # Test 2: Get recent messages
        echo ""
        echo "📬 Checking recent messages..."
        RECENT=$(curl -s -X GET -u "${NC_USER}:${NC_PASS}" \
            -H "OCS-APIRequest: true" \
            "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}")
        
        MSG_COUNT=$(echo "$RECENT" | grep -c "<id>" || echo "0")
        echo "📊 Found approximately $MSG_COUNT message elements in response"
        
        # Test 3: Send a test message
        echo ""
        echo "📤 Sending test message..."
        TEST_MSG="[SYSTEM] Test message from talk.sh - $(date '+%Y-%m-%d %H:%M:%S')"
        SEND_RESP=$(curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
            -H "OCS-APIRequest: true" \
            -H "Content-Type: application/json" \
            -d "{\"message\": \"$TEST_MSG\"}" \
            "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${NC_TOKEN}")
        
        if echo "$SEND_RESP" | grep -q "<status>ok</status>"; then
            echo "✅ Test message sent successfully!"
        else
            echo "❌ Failed to send test message"
        fi
        
        echo ""
        echo "────────────────────────────────────────────"
        echo "🧪 Test complete!"
        ;;
        
    *)
        echo "Nextcloud Talk Conversation Helper"
        echo ""
        echo "Usage: $0 <command> [options]"
        echo ""
        echo "Commands:"
        echo "  send <message>    Send a message to #AI-Agents Room"
        echo "  receive           Check for new messages"
        echo "  poll              Check for new messages (alias for receive)"
        echo "  chat              Interactive two-way chat mode"
        echo "  test              Run connection tests"
        echo ""
        echo "Examples:"
        echo "  $0 send Hello from Lumina!"
        echo "  $0 receive"
        echo "  $0 chat"
        echo ""
        echo "Configuration:"
        echo "  User: $NC_USER"
        echo "  Room: #AI-Agents (token: $NC_TOKEN)"
        ;;
esac
