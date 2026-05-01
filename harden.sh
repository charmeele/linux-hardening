#!/bin/bash

# Цвета для вывода
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}[*] Запуск процесса Hardening системы...${NC}"
echo "--------------------------------------------------"

# 1. Обновление системы
echo -e "[*] Обновление пакетов системы..."
apt-get update && apt-get upgrade -y

# 2. Настройка фаервола UFW (Uncomplicated Firewall)
echo -e "[*] Настройка фаервола UFW..."
# Запрещаем всё входящее, разрешаем только SSH (порт 22) и HTTP/S (80, 443)
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
echo -e "${GREEN}[+] Фаервол настроен и активирован.${NC}"

# 3. Защита SSH
echo -e "[*] Усиление безопасности SSH..."
# Отключаем вход под root по SSH
sed -i 's/^#PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config
sed -i 's/^PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config
# Отключаем пустые пароли
sed -i 's/^#PermitEmptyPasswords yes/PermitEmptyPasswords no/' /etc/ssh/sshd_config
systemctl restart ssh
echo -e "${GREEN}[+] SSH защищен (Root login disabled).${NC}"

# 4. Отключение ненужных/опасных служб
echo -e "[*] Отключение небезопасных служб..."
# Пример: отключение telnet и rsh (если установлены)
apt-get purge -y telnet rsh-client rsh-server 2>/dev/null
echo -e "${GREEN}[+] Небезопасные службы удалены.${NC}"

# 5. Ограничение прав на важные файлы
echo -e "[*] Настройка прав доступа к системным файлам..."
chmod 600 /etc/shadow
chmod 600 /etc/gshadow
echo -e "${GREEN}[+] Права доступа к /etc/shadow ограничены.${NC}"

echo "--------------------------------------------------"
echo -e "${GREEN}[V] Система успешно закалена!${NC}"
echo "Рекомендуется перезагрузить систему для применения всех настроек."