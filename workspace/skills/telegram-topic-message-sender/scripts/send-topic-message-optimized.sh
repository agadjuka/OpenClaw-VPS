#!/usr/bin/env bash
set -euo pipefail

TOKEN="${TG_BOT_TOKEN:-}"
CHAT_ID=""
TOPIC_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --chat-id) CHAT_ID="$2"; shift 2 ;;
    --topic-id) TOPIC_ID="$2"; shift 2 ;;
    *) break ;;
  esac
done

# Берем последний аргумент как сообщение
MESSAGE="${*: -1}"

curl -s -X POST "https://api.telegram.org/bot$TOKEN/sendMessage" \
  -d chat_id="$CHAT_ID" \
  -d message_thread_id="$TOPIC_ID" \
  -d text="$MESSAGE" > /dev/null
