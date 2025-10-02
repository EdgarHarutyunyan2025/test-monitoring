
Этот скрипт предназначен для мониторинга работы процесса nginx и проверки доступности удаленного сервера. Скрипт выполняет следующие действия:
1. Проверяет, запущен ли процесс nginx.
2. Логирует текущий PID процесса nginx в файл.
3. Периодически проверяет доступность сервера через HTTP запрос (с использованием `curl`).
4. Логирует все действия в файл `/var/log/monitoring.log`.

## Требования
- **nginx** должен быть установлен и запущен на сервере.
- Убедитесь, что у вас есть доступ на запись в файл `/var/log/monitoring.log`.
- Установлен `curl` для проверки доступности сервера.

## Как настроить

1. Скачайте или скопируйте скрипт в файл, например, `monitor_nginx.sh`.

2. Дайте скрипту права на выполнение:
    ```bash
    chmod +x /usr/local/bin/monitor_nginx.sh
    ```

3. Убедитесь, что у вас есть файл логов `/var/log/monitoring.log`. Если его нет, скрипт создаст его автоматически при первом запуске.

4. Настройка сервисов systemd для автоматического запуска скрипта.

## Создание systemd юнита

1. Создайте юнит-файл для systemd:
    ```bash
    sudo nano /etc/systemd/system/monitor-nginx.service
   ```

2. Вставьте в файл следующее содержимое:

    ```ini
    [Unit]
    Description=Мониторинг процесса nginx
    After=network.target

    [Service]
    ExecStart=/usr/local/bin/monitor_nginx.sh
    Restart=always
    User=root
    # Замените 'root' на нужного пользователя, если необходимо

    [Install]
    WantedBy=multi-user.target
    ```

3. Перезагрузите systemd, чтобы он распознал новый сервис:
    ```bash
    sudo systemctl daemon-reload
    ```

4. Включите и запустите сервис:
    ```bash
    sudo systemctl enable monitor-nginx.service
    sudo systemctl start monitor-nginx.service
    ```

5. Проверка статуса сервиса:
    ```bash
    sudo systemctl status monitor-nginx.service
    ```

## Логи

- Все логи работы скрипта записываются в файл `/var/log/monitoring.log`.
- Чтобы просмотреть логи работы сервиса через `journalctl`:
    ```bash
    sudo journalctl -u monitor-nginx.service
    ```

## Примечания

- Скрипт записывает в лог файл информацию о текущем процессе nginx и проверке доступности сервера.
- В случае ошибок или изменений состояния процесса nginx (например, перезапуска), они также будут записаны в лог.
- Скрипт автоматически обновляет PID процесса nginx в файле `/tmp/nginx_monitor.pid`.

---
