#!/bin/bash

if [ $# -ne 1 ] || ! [[ "$1" =~ ^[1-4]$ ]]; then
    echo "Нужен параметр: 1 || 2 || 3 || 4"
    exit 1
fi

LOG_DIR="../04/logs"
OUTPUT="goaccess_report.html"

case "$1" in
    1) # записи по коду ответа
        goaccess "$LOG_DIR"/*.log -o "goaccess_report1.html" --log-format=COMBINED
        echo "Отчет создан: goaccess_report1.html"
        ;;
    2) # уникальные IP
        goaccess "$LOG_DIR"/*.log -o "goaccess_report2.html" --log-format=COMBINED \
            --ignore-panel=REQUESTS,REQUESTS_STATIC,NOT_FOUND
        echo "Отчет создан: goaccess_report2.html"
        ;;
    3) # запросы с ошибками
        grep -E " (4[0-9][0-9]|5[0-9][0-9]) " "$LOG_DIR"/*.log | sed 's/^.*\.log://' > /tmp/errors.log
        goaccess /tmp/errors.log -o "goaccess_report3.html" --log-format=COMBINED
        rm /tmp/errors.log
        echo "Отчет создан: goaccess_report3.html"
        ;;
    4) # ip из ошибочных запросов
        grep -E " (4[0-9][0-9]|5[0-9][0-9]) " "$LOG_DIR"/*.log | sed 's/^.*\.log://' > /tmp/errors.log
        goaccess /tmp/errors.log -o "goaccess_report4.html" --log-format=COMBINED \
            --ignore-panel=REQUESTS,REQUESTS_STATIC,NOT_FOUND
        rm /tmp/errors.log
        echo "Отчет создан: goaccess_report4.html"
        ;;
esac