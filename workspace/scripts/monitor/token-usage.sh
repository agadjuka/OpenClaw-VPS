#!/bin/bash
# Скрипт для подсчета токенов за сегодня

TODAY=$(date -u +"%Y-%m-%d")
TOTAL_TOKENS=0
TOTAL_COST=0

# Ищем все файлы сессий
SESSION_FILES=$(find /root/.openclaw/agents/*/sessions/ -name "*.jsonl" -type f)

for file in $SESSION_FILES; do
  # Извлекаем токены только из сообщений за сегодня, где есть поле usage
  # jq -s: читает весь файл как массив, но так как файлы могут быть большими, лучше построчно
  # Фильтруем строки за сегодня и с usage
  TOKENS=$(grep "$TODAY" "$file" | jq -r 'select(.message.usage.totalTokens != null) | .message.usage.totalTokens' | awk '{s+=$1} END {print s}')
  COST=$(grep "$TODAY" "$file" | jq -r 'select(.message.usage.cost.total != null) | .message.usage.cost.total' | awk '{s+=$1} END {print s}')
  
  if [[ -n "$TOKENS" && "$TOKENS" != "0" ]]; then
    TOTAL_TOKENS=$((TOTAL_TOKENS + TOKENS))
  fi
  
  if [[ -n "$COST" && "$COST" != "0" ]]; then
    # Bash не умеет складывать float, используем bc
    TOTAL_COST=$(echo "$TOTAL_COST + $COST" | bc)
  fi
done

echo "📊 Использование токенов за сегодня ($TODAY):"
echo "🔹 Токенов: $TOTAL_TOKENS"
echo "💸 Затраты: \$${TOTAL_COST}"
