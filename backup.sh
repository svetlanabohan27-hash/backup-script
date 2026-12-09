#!/bin/bash
set -e

# Создаем глобальные переменные
BACKUP_DIR="/backup"
SOURCE_DIRS=("/etc" "/home" "/var/log")
RETENTION_DAYS=30
LOG_FILE="/var/log/backup.log"
DATE=$(date "+%Y-%m-%d_%H-%M-%S")
BACKUP_NAME="backup-$DATE.tar.gz"

# Функция логирования
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a $LOG_FILE
}

# Папка для бэкапа
mkdir -p $BACKUP_DIR

# Архивация
log "Начинаю резервное копирование...😎"
tar -czf "$BACKUP_DIR/$BACKUP_NAME" "${SOURCE_DIRS[@]}" 2>>$LOG_FILE
if [ $? -eq 0 ]; then
    log "Бэкап саздан: $BACKUP_DIR/$BACKUP_NAME"
else
    log "ОШИБКА при создании бэкапа!"
    exit 1
fi

# Удаление старых бэкапов
log "Удаляю бэкапы страше $RETENTION_DAYS дней..."
find $BACKUP_DIR -name "backup-*.tar.gz" -mtime +$RETENTION_DAYS -delete -print| while read file; do
    log "Удален $file"
done

log "Резервное копирование завершено...🎉"
