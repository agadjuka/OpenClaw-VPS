#!/bin/bash
# Суммируем totalTokens из всех файлов сессий за сегодня (2026-04-18)
grep -h '"totalTokens":' ~/.openclaw/agents/main/sessions/*.jsonl | sed -E 's/.*"totalTokens":([0-9]+).*/\1/' | awk '{s+=$1} END {print s}'
