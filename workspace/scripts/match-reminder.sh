#!/bin/bash
# Скрипт отправки состава в личку

CHAT_ID="261617302"
MANAGER_SCRIPT="../scripts/man-utd-manager.sh"

# Получаем ID ближайшего матча
MATCH_DATA=$($MANAGER_SCRIPT next)
MATCH_ID=$(echo "$MATCH_DATA" | grep -o "ID: [0-9]*" | awk '{print $2}')

# Получаем состав
LINEUP_INFO=$($MANAGER_SCRIPT info "$MATCH_ID")

# Отправка в личку
openclaw message send --channel telegram --target "$CHAT_ID" --message "Состав на матч:
$LINEUP_INFO"
