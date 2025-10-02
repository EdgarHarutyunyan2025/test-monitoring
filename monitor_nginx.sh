#!/bin/bash

LOG_FILE="/var/log/monitoring.log"
PID_FILE="/tmp/nginx_monitor.pid"
ENDPOINT="http://3.75.182.51:80" 

# Check if log file exists, create it if it doesn't
if [ ! -f "$LOG_FILE" ]; then
    sudo touch "$LOG_FILE" || { echo "Error: Cannot create $LOG_FILE"; exit 1; }
    sudo chmod 664 "$LOG_FILE" || { echo "Error: Cannot set permissions on $LOG_FILE"; exit 1; }
fi

# Function to log messages with timestamp
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S'): $1" | sudo tee -a "$LOG_FILE" > /dev/null || echo "Error: Cannot write to $LOG_FILE"
}

# Debug: Log script start
log_message "Скрипт запущен"

# Check if nginx is running
if pidof /usr/sbin/nginx > /dev/null; then
    # Get current PID of nginx master process
    CURRENT_PID=$(pidof /usr/sbin/nginx | awk '{print $1}')

    log_message "Процесс 'nginx' работает, PID: $CURRENT_PID"

    # Check if PID file exists and read previous PID
    if [ -f "$PID_FILE" ]; then
        PREV_PID=$(cat "$PID_FILE")
        if [ "$CURRENT_PID" != "$PREV_PID" ]; then
            log_message "Процесс 'nginx' перезапущен. Предыдущий PID: $PREV_PID, Новый PID: $CURRENT_PID"
        fi
    else
        log_message "Мониторинг 'nginx' начат. Начальный PID: $CURRENT_PID"
    fi

    # Update PID file
    echo "$CURRENT_PID" > "$PID_FILE"

    # Check the monitoring endpoint
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" --connect-timeout 10 "$ENDPOINT" 2>/tmp/curl_error.log)
    if [ "$RESPONSE" = "200" ]; then
        log_message "Сервер мониторинга ($ENDPOINT) доступен. Код ответа: $RESPONSE"
    else
        CURL_ERROR=$(cat /tmp/curl_error.log)
        log_message "Сервер мониторинга ($ENDPOINT) недоступен. Код ответа: $RESPONSE, Ошибка: $CURL_ERROR"
    fi
else
    log_message "Процесс 'nginx' не запущен"
    # If not running, clean up PID file if needed
    if [ -f "$PID_FILE" ]; then
        rm -f "$PID_FILE"
        log_message "Процесс 'nginx' остановлен. Мониторинг приостановлен."
    fi
fi
