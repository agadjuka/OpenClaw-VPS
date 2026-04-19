#!/bin/bash
# Скрипт расчета стоимости всего процесса (по ID сообщения пользователя)
# Использование: ./analyze-process.sh <message_id>

MSG_ID=$1
SESSION_FILE="/root/.openclaw/agents/note_taker/sessions/a18210f8-f5ee-4d4d-b3a8-e3fc8d3e8efb.jsonl"

echo "📊 Анализ стоимости процесса (сообщение ID: $MSG_ID):"
echo "---------------------------------------------------"

# Ищем сообщение пользователя по message_id (из metadata)
# И собираем все следующие записи (ответы агентов) до следующего сообщения пользователя
# В логах OpenClaw структура сессии линейная
awk -v mid="\"message_id\":\"$MSG_ID\"" '
  $0 ~ mid {found=1}
  found && /"role":"assistant"/ {print}
  found && /"role":"user"/ && $0 !~ mid {found=0; exit}
' "$SESSION_FILE" | jq -s '
  . as $logs |
  {
    total_tokens: (map(.message.usage.totalTokens) | add),
    total_cost: (map(.message.usage.cost.total) | add),
    agents: (map(.message.role) | unique)
  }
' | while read -r line; do
    TOKENS=$(echo "$line" | jq -r '.total_tokens')
    COST=$(echo "$line" | jq -r '.total_cost')
    echo "Итого токенов: $TOKENS"
    echo "Итого стоимость: \$$COST"
done
EOF
chmod +x ../scripts/monitor/analyze-process.sh
