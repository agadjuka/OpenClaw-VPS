#!/bin/bash
# Сохраняем текущий расход в файл истории
DATE=$(date +%Y-%m-%d)
LOG_FILE="memory/usage-history.log"
USAGE=$(grep -h '"totalTokens":' ~/.openclaw/agents/main/sessions/*.jsonl | sed -E 's/.*"totalTokens":([0-9]+).*/\1/' | awk '{s+=$1} END {print s}')
echo "$DATE: $USAGE" >> "$LOG_FILE"
echo "Расход за $DATE зафиксирован: $USAGE токенов."
