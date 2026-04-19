#!/bin/bash
# Скрипт детального анализа затрат LLM по сессиям с расчетом прогноза
# Использование: ./analyze-tokens.sh [limit]

LIMIT=${1:-10}
SESSION_FILE="/root/.openclaw/agents/note_taker/sessions/a18210f8-f5ee-4d4d-b3a8-e3fc8d3e8efb.jsonl"

# Собираем данные в массив для расчетов
DATA=$(jq -c 'select(.type == "message" and .message.role == "assistant" and .message.usage != null)' "$SESSION_FILE" | tail -n "$LIMIT")

# Считаем сумму и среднее
COUNT=$(echo "$DATA" | wc -l)
SUM_COST=$(echo "$DATA" | jq -s 'map(.message.usage.cost.total) | add')
AVG_COST=$(echo "$SUM_COST / $COUNT" | bc -l)
PROJ_100_COST=$(echo "$AVG_COST * 100" | bc -l)

echo "📊 Статистика за последние $LIMIT запросов:"
echo "---------------------------------------------------"
echo "💰 Средняя стоимость запроса: \$$(printf "%.6f" "$AVG_COST")"
echo "📈 Прогноз стоимости 100 сообщений: \$$(printf "%.2f" "$PROJ_100_COST")"
echo "---------------------------------------------------"

echo "$DATA" | while read -r line; do
    COST=$(echo "$line" | jq -r '.message.usage.cost.total')
    TS=$(echo "$line" | jq -r '.timestamp')
    TEXT=$(echo "$line" | jq -r '.message.content[0].text // "Нет текста"')
    
    echo "📅 $TS | 💰 \$$COST | 📝 ${TEXT:0:50}..."
done
