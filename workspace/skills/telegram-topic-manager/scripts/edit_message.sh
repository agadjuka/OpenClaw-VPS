#!/bin/bash
# Usage: ./edit_message.sh <BOT_TOKEN> <CHAT_ID> <MESSAGE_ID> <NEW_TEXT>
TOKEN=$1
CHAT_ID=$2
MSG_ID=$3
TEXT=$4

if [ -z "$TEXT" ]; then
    echo "Usage: ./edit_message.sh <BOT_TOKEN> <CHAT_ID> <MESSAGE_ID> <NEW_TEXT>"
    exit 1
fi

curl -s -X POST "https://api.telegram.org/bot${TOKEN}/editMessageText" \
    -d "chat_id=${CHAT_ID}" \
    -d "message_id=${MSG_ID}" \
    -d "text=${TEXT}"
