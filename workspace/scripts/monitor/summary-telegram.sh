#!/bin/bash
# Исправленный скрипт анализа затрат
# Берем данные из текущей активной сессии
LOG_DIR="/root/.openclaw/logs"
# Берем самый свежий лог
LOG_FILE=$(ls -t "$LOG_DIR"/*.log 2>/dev/null | head -n 1)

if [ -z "$LOG_FILE" ]; then
    echo "Нет доступных логов для анализа."
    exit 1
fi

LIMIT=15
# Парсим лог, ищем записи с usage и считаем
DATA=$(grep -h "usage" "$LOG_FILE" | tail -n "$LIMIT")

echo "📊 Отчет по токенам (последние $LIMIT записей):"
echo "-----------------------------------"
echo "$DATA" | jq -r '
    .usage as $u | 
    "📅 \(.timestamp[5:16]) | 💰 $\($u.cost.total // 0) | 📝 \(.content[:30] | gsub("\n"; " "))"
'
