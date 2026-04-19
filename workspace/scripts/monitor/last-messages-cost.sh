#!/bin/bash
# Нативный скрипт мониторинга токенов через openclaw sessions --json

echo "📊 Нативная статистика использования токенов:"
echo "--------------------------------------------"

openclaw sessions --all-agents --json | jq -r '
  .sessions[] | 
  select(.totalTokens != null) | 
  "🤖 Агент: \(.agentId) | Сессия: \(.sessionId | .[0:8])\n   Модель: \(.model)\n   Вх: \(.inputTokens) | Исх: \(.outputTokens) | Итого: \(.totalTokens) токенов\n--------------------------------------------"
'
