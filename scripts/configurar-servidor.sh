#!/usr/bin/env bash
set -e

ip addr flush dev eth0
ip addr add 10.7.1.66/27 dev eth0
ip link set eth0 up
ip route replace default via 10.7.1.65
printf 'nameserver 8.8.8.8\n' > /etc/resolv.conf

apt update
DEBIAN_FRONTEND=noninteractive apt install -y apache2 openssh-server

mkdir -p /run/sshd
id lgomez >/dev/null 2>&1 || useradd -m -s /bin/bash lgomez
echo "Defina la contraseña del usuario lgomez:"
passwd lgomez
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config

cat > /var/www/html/index.html <<'HTML'
<!doctype html>
<html lang="es">
<head><meta charset="utf-8"><title>Servidor WEB</title></head>
<body>
  <h1>Servidor WEB operativo</h1>
  <p>Lisbeth Gómez - 2025-0701</p>
  <p>Servidor: 10.7.1.66</p>
</body>
</html>
HTML

service ssh restart
service apache2 restart

ss -tln | grep -E ':22|:80'
