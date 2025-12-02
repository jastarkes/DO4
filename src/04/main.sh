#!/bin/bash

mkdir -p logs

CODES=(200 201 400 401 403 404 500 501 502 503)
METHODS=(GET POST PUT PATCH DELETE)
URLS=("/index.html" "/about.html" "/contact.php" "/api/users" "/api/products" "/login" "/register" "/dashboard" "/profile" "/settings")
AGENTS=(
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
  "Chrome/91.0.4472.124 Safari/537.36"
  "Firefox/89.0 (compatible; Googlebot/2.1; +http://www.google.com/bot.html)"
  "Opera/9.80 (Windows NT 6.1; WOW64) Presto/2.12.388 Version/12.18"
)

for day in {1..5}; do
  DATE=$(date -d "today - $day days" +%Y%m%d)
  LOG_FILE="logs/access_$DATE.log"
  
  ENTRIES=$((RANDOM % 901 + 100))
  
  > "$LOG_FILE"
  
  for ((i=1; i<=ENTRIES; i++)); do
    IP="$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256))"
    CODE=${CODES[$((RANDOM % ${#CODES[@]}))]}
    METHOD=${METHODS[$((RANDOM % ${#METHODS[@]}))]}
    URL=${URLS[$((RANDOM % ${#URLS[@]}))]}
    AGENT=${AGENTS[$((RANDOM % ${#AGENTS[@]}))]}
    SIZE=$((RANDOM % 10000 + 100))
    HOUR=$((i / 300))
    MINUTE=$(((i % 300) / 5))
    SECOND=$((i % 60))
    LOG_DATE=$(date -d "$DATE" +%d/%b/%Y)
    
    echo "$IP - - [$LOG_DATE:$(printf "%02d:%02d:%02d" $HOUR $MINUTE $SECOND) +0000] \"$METHOD $URL HTTP/1.1\" $CODE $SIZE \"-\" \"$AGENT\"" >> "$LOG_FILE"
  done
  
  echo "Создан файл $LOG_FILE с $ENTRIES записями"
done
