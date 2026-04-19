#!/bin/bash
# Скрипт для работы с данными МЮ
# Требует переменную окружения API_SPORT

if [[ -z "${API_SPORT:-}" ]]; then
  echo "Ошибка: API_SPORT не задан."
  exit 1
fi

BASE_URL="https://api.football-data.org/v4"
TEAM_ID=66 # Manchester United ID

# 1. Получение ближайшего матча
get_next_match() {
  RESPONSE=$(curl -s -H "X-Auth-Token: $API_SPORT" \
    "$BASE_URL/teams/$TEAM_ID/matches?status=SCHEDULED&limit=1")
    
  MATCH=$(echo "$RESPONSE" | jq -r '.matches[0]')
  
  if [[ "$MATCH" == "null" ]]; then
    echo "Матчей не найдено."
    return
  fi
  
  HOME_TEAM=$(echo "$MATCH" | jq -r '.homeTeam.name')
  AWAY_TEAM=$(echo "$MATCH" | jq -r '.awayTeam.name')
  
  if [[ "$HOME_TEAM" == "Manchester United FC" ]]; then
      OPPONENT=$AWAY_TEAM
  else
      OPPONENT=$HOME_TEAM
  fi
  
  DATE_UTC=$(echo "$MATCH" | jq -r '.utcDate')
  BALI_TIME=$(TZ="Asia/Singapore" date -d "$DATE_UTC" +"%d %B в %H:%M" | \
    sed 's/January/января/;s/February/февраля/;s/March/марта/;s/April/апреля/;s/May/мая/;s/June/июня/;s/July/июля/;s/August/августа/;s/September/сентября/;s/October/октября/;s/November/ноября/;s/December/декабря/')
  
  MATCH_ID=$(echo "$MATCH" | jq -r '.id')
  
  echo "$OPPONENT, $BALI_TIME, ID: $MATCH_ID"
}

# 2. Получение информации по конкретному ID матча
get_match_info() {
  local MATCH_ID=$1
  RESPONSE=$(curl -s -H "X-Auth-Token: $API_SPORT" \
    "$BASE_URL/matches/$MATCH_ID")
  
  HOME=$(echo "$RESPONSE" | jq -r '.homeTeam.name')
  AWAY=$(echo "$RESPONSE" | jq -r '.awayTeam.name')
  DATE_UTC=$(echo "$RESPONSE" | jq -r '.utcDate')
  BALI_TIME=$(TZ="Asia/Singapore" date -d "$DATE_UTC" +"%d %B в %H:%M" | \
    sed 's/January/января/;s/February/февраля/;s/March/марта/;s/April/апреля/;s/May/мая/;s/June/июня/;s/July/июля/;s/August/августа/;s/September/сентября/;s/October/октября/;s/November/ноября/;s/December/декабря/')
  
  echo "Матч: $HOME vs $AWAY"
  echo "Дата: $BALI_TIME"
  
  LINEUPS=$(echo "$RESPONSE" | jq -r '.lineups[]? | .team.name + ": " + ([.startXI[].player.name] | join(", "))')
  
  if [[ -n "$LINEUPS" ]]; then
    echo "Составы:"
    echo "$LINEUPS"
  else
    echo "Состав еще не опубликован."
  fi
}

case "${1:-}" in
  next) get_next_match ;;
  info) get_match_info "$2" ;;
  *) echo "Использование: $0 {next|info <match_id>}" ;;
esac
