#!/bin/sh

# Генерируем ключи при первом запуске
if [ ! -f /etc/wireguard/privatekey ]; then
    mkdir -p /etc/wireguard
    cd /etc/wireguard
    wg genkey | tee privatekey | wg pubkey > publickey
    chmod 600 privatekey
fi

# Создаем базовый конфиг
cat > /etc/wireguard/wg0.conf << EOF
[Interface]
PrivateKey = $(cat /etc/wireguard/privatekey)
Address = 10.8.0.1/24
ListenPort = 51820
SaveConfig = false

PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -A FORWARD -o wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -D FORWARD -o wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE
EOF

# Запускаем WireGuard
wg-quick up wg0

# Показываем публичный ключ для клиента
echo "=========================================="
echo "✅ VPN Сервер запущен!"
echo "📋 Ваш публичный ключ сервера:"
cat /etc/wireguard/publickey
echo "=========================================="

# Бесконечный цикл
while true; do
    sleep 60
done