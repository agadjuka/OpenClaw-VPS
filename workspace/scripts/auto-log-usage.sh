#!/bin/bash
# Скрипт для cron
DATE=$(date +%Y-%m-%d)
LOG_FILE="/root/.openclaw/workspace/memory/usage-history.log"
USAGE=$(grep -h '"totalTokens":' /root/.openclaw/agents/main/sessions/*.jsonl | sed -E 's/.*"totalTokens":([0-9]+).*/\1/' | awk '{s+=$1} END {print s}')
echo "$DATE: $USAGE" >> "$LOG_FILE"
