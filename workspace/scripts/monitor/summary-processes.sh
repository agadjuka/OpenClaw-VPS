#!/bin/bash
# Анализ 10 последних процессов
LIMIT=${1:-10}
SESSION_FILE="/root/.openclaw/agents/note_taker/sessions/a18210f8-f5ee-4d4d-b3a8-e3fc8d3e8efb.jsonl"

# Получаем список ID сообщений
IDs=$(jq -r 'select(.type=="message" and .message.role=="user") | .message.id' "$SESSION_FILE" | tail -n "$LIMIT")

for mid in $IDs; do
    # Краткий текст
    TEXT=$(grep -C 2 "\"message_id\":\"$mid\"" "$SESSION_FILE" | grep '"text":' | head -n 1 | jq -r '.text' | cut -c1-30)
    
    # Считаем токены и стоимость для ассистента до следующего юзера
    STATS=$(awk -v mid="\"message_id\":\"$mid\"" '
        $0 ~ mid {found=1}
        found && /"role":"assistant"/ {
            t += gensub(/.*"totalTokens":([0-9]+).*/, "\\1", "g") + 0;
            c += gensub(/.*"cost":{"total":([0-9.]+).*/, "\\1", "g") + 0
        }
        found && /"role":"user"/ && $0 !~ mid {found=0; exit}
        END {printf "%.0f токенов | $%.4f", t, c}
    ' "$SESSION_FILE")
    
    echo "ID: $mid | Текст: $TEXT | $STATS"
done
EOF
chmod +x ../scripts/monitor/summary-processes.sh
../scripts/monitor/summary-processes.sh 10
