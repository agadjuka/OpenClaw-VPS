#!/bin/bash
#
# ВАЖНО: этот скрипт не нужен для обработки голосовых в топиках OpenClaw.
#
# Gateway OpenClaw уже получает апдейты того же бота через getUpdates (см. ~/.openclaw/telegram/update-offset-default.json).
# Второй параллельный опрос getUpdates тем же токеном либо не получит апдейты, либо будет конфликтовать с gateway.
#
# Рабочая схема:
# 1) В ~/.openclaw/openclaw.json задайте для нужной группы/топика requireMention: false
#    (или оставьте requireMention: true и пишите в голосовом явное @mention бота).
# 2) Перезапустите gateway (systemctl --user restart openclaw-gateway или как у вас настроено).
# 3) Сообщения попадут в сессию вида agent:main:telegram:group:<chatId>:topic:<topicId>.
#
# Если когда-нибудь понадобится отладочный опрос API — включите явно:
#   ALLOW_VOICE_MONITOR=1 TELEGRAM_BOT_TOKEN='...' ./scripts/voice-monitor.sh
#
set -euo pipefail

if [[ "${ALLOW_VOICE_MONITOR:-}" != "1" ]]; then
  echo "voice-monitor.sh отключён по умолчанию. Читайте комментарий в начале файла."
  echo "Для голосовых в топике используйте настройку channels.telegram.groups в openclaw.json."
  exit 0
fi

for cmd in curl jq; do
  command -v "$cmd" >/dev/null 2>&1 || { echo "Нужна команда: $cmd"; exit 1; }
done

TOKEN="${TELEGRAM_BOT_TOKEN:-}"
if [[ -z "$TOKEN" ]]; then
  echo "Задайте TELEGRAM_BOT_TOKEN в окружении."
  exit 1
fi

URL="https://api.telegram.org/bot${TOKEN}/getUpdates"
LAST_UPDATE_ID=0
echo "Отладочный мониторинг (не используйте вместе с openclaw gateway!)…"

while true; do
  UPDATES=$(curl -s "${URL}?offset=${LAST_UPDATE_ID}")
  RESULT=$(echo "$UPDATES" | jq -r '.result[-1].update_id // 0')
  if [[ "$RESULT" =~ ^[0-9]+$ ]] && [[ "$RESULT" -gt "$LAST_UPDATE_ID" ]]; then
    LAST_UPDATE_ID=$((RESULT + 1))
    echo "$UPDATES" | jq -c '.result[]' | while read -r update; do
      THREAD_ID=$(echo "$update" | jq -r '.message.message_thread_id // empty')
      VOICE=$(echo "$update" | jq -r '.message.voice // .message.audio // empty')
      if [[ -n "$THREAD_ID" && -n "$VOICE" ]]; then
        echo "Голосовое в топике $THREAD_ID (отладка): $VOICE"
      fi
    done
  fi
  sleep 2
done
