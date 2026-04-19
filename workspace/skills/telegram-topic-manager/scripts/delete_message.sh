#!/bin/bash
# Usage: ./delete_message.sh <BOT_TOKEN> <CHAT_ID> <MESSAGE_ID>
TOKEN=$1
CHAT_ID=$2
MSG_ID=$3

if [ -z "$MSG_ID" ]; then
    echo "Usage: ./delete_message.sh <BOT_TOKEN> <CHAT_ID> <MESSAGE_ID>"
    exit 1
fi

curl -s -X POST "https://api.telegram.org/bot${TOKEN}/deleteMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "message_id=${MSG_ID}"
