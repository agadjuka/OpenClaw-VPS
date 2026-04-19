#!/bin/bash
# Скрипт создания топика в Telegram
# Требует BOT_TOKEN в переменных окружения

if [[ -z "${BOT_TOKEN:-}" ]]; then
  echo "Ошибка: BOT_TOKEN не задан."
  exit 1
fi

CHAT_ID="-1003565396405"
TOPIC_NAME="Команды OpenKlo"

curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/createForumTopic" \
  -d "chat_id=$CHAT_ID" \
  -d "name=$TOPIC_NAME" \
  | jq .
