#!/bin/bash
# MCP Wrapper for Nextcloud Talk sending
# Usage: This script acts as an MCP-compatible wrapper for the nc-send.sh functionality

# Read the JSON-RPC request from stdin
read -r REQUEST

# Extract method and params using jq if available, otherwise use basic parsing
if command -v jq >/dev/null 2>&1; then
    METHOD=$(echo "$REQUEST" | jq -r '.method // empty')
    PARAMS=$(echo "$REQUEST" | jq -r '.params // {}')
else
    # Basic parsing with grep/sed (jq not available)
    METHOD=$(echo "$REQUEST" | grep -o '"method"[^,}]*' | sed 's/.*"method"[^"]*"\([^"]*\)".*/\1/')
    PARAMS="{}"
fi

# Initialize response
RESPONSE=''

case "$METHOD" in
    "tools/list")
        # Return available tools
        RESPONSE='{"jsonrpc":"2.0","result":{"tools":[{"name":"talk_send_message","description":"Send a message to a Nextcloud Talk room","inputSchema":{"type":"object","properties":{"message":{"type":"string","description":"Message to send"},"roomToken":{"type":"string","description":"Room token (overrides default)"}},"required":["message"]}}]},"id":null}'
        ;;
    "tools/call")
        # Extract message and roomToken from params
        if command -v jq >/dev/null 2>&1; then
            MESSAGE=$(echo "$PARAMS" | jq -r '.message // empty')
            ROOM_TOKEN=$(echo "$PARAMS" | jq -r '.roomToken // empty')
        else
            MESSAGE=$(echo "$PARAMS" | grep -o '"message"[^,}]*' | sed 's/.*"message"[^"]*"\([^"]*\)".*/\1/')
            ROOM_TOKEN=""
        fi

        # Use environment token if no override
        TOKEN="${ROOM_TOKEN:-$NC_TOKEN}"

        # Send the message using curl
        RESULT=$(curl -s -X POST -u "${NC_USER}:${NC_PASS}" \
            -H "OCS-APIRequest: true" \
            -H "Content-Type: application/json" \
            -d "{\"message\": \"$MESSAGE\"}" \
            "${NC_URL}/ocs/v2.php/apps/spreed/api/v1/chat/${TOKEN}" 2>&1)

        # Check if successful
        if echo "$RESULT" | grep -q "<status>ok</status>"; then
            RESPONSE='{"jsonrpc":"2.0","result":{"message":"Message sent successfully"},"id":null}'
        else
            RESPONSE="{\"jsonrpc\":\"2.0\",\"error\":{\"code\":-32600,\"message\":\"Failed to send message\",\"data\":\"$RESULT\"},\"id\":null}"
        fi
        ;;
    "initialize")
        # MCP initialize response
        RESPONSE='{"jsonrpc":"2.0","result":{"protocolVersion":"2024-11-05","capabilities":{"tools":{}},"serverInfo":{"name":"nextcloud-talk-mcp","version":"1.0.0"}},"id":1}'
        ;;
    *)
        # Unknown method
        RESPONSE='{"jsonrpc":"2.0","error":{"code":-32601,"message":"Method not found"},"id":null}'
        ;;
esac

# Output response
echo "$RESPONSE"
