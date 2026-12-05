#!/usr/bin/env bash
set -euo pipefail
# -e stopper ved fejl
# -u stopper hvis der er udefinerede variabler
# -o pipefail stopper hele afviklingen, hvis der blott sker en enkel fejl

# --- vars ---
DB_NAME="nextcloud"
DB_USER="nextclouduser"
DB_PASS="!Gruppe1?"
INSTALL_DIR="/var/www/nextcloud"
TMP_DIR="/var/tmp/nextcloud-install"
WEB_USER="www-data"

mkdir -p "$TMP_DIR"

cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

# renser tmp mappen - rekursivt og force. Den vil kun melde fejl ved manglende rettigheder

if [[ $EUID -ne 0 ]]; then
   echo "Fejl: Scriptet skal køres som root." >&2
   exit 1
fi
# checker om man er root/sudo

export DEBIAN_FRONTEND=noninteractive
# fortæller apt, at vi ikke ønsker dialoger

echo "[1/6] Opdaterer system og installerer pakker..."
#opdaterer og installerer pakker og programmer - både OS og relevante
apt-get update -q
apt-get upgrade -y -q
apt-get install -y -q \
    apache2 mariadb-server unzip wget gnupg \
    libapache2-mod-php php-gd php-mysql php-curl \
    php-mbstring php-intl php-gmp php-xml php-imagick php-zip clamav clamav-daemon

echo "[2/6] Konfigurerer MariaDB..."
#vi starter MariaDB og eksekverer vores SQL, der tager variabler fra vores [vars] område
systemctl enable --now mariadb
mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
ALTER USER '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF

echo "[3/6] Henter og GPG-verificerer Nextcloud..."
cd "$TMP_DIR"
wget -q https://download.nextcloud.com/server/releases/latest.zip
wget -q https://download.nextcloud.com/server/releases/latest.zip.asc
wget -q https://nextcloud.com/nextcloud.asc

gpg --batch --import nextcloud.asc
gpg --batch --verify latest.zip.asc latest.zip

#henter nextcloud filerne og checker checksum på filerne

echo "[4/6] Udpakker og sætter rettigheder..."
unzip -q latest.zip
rm -rf "$INSTALL_DIR"
mv nextcloud "$INSTALL_DIR"
chown -R www-data:www-data "$INSTALL_DIR"

echo "[5/6] Konfigurerer Apache..."
cat <<EOF > /etc/apache2/sites-available/nextcloud.conf
Alias /nextcloud "${INSTALL_DIR}/"

<Directory ${INSTALL_DIR}/>
  Require all granted
  AllowOverride All
  Options FollowSymLinks MultiViews

  <IfModule mod_dav.c>
    Dav off
  </IfModule>
</Directory>
EOF
#Vi dumper text ind i  vores nextcloud conf fil - som senere hentes ind i apache vhosts

a2enmod rewrite headers env dir mime >/dev/null
a2ensite nextcloud.conf >/dev/null

echo "[6/6] Genindlæser Apache og optimerer til 24 brugere..."

# Justerer hvor mange instanser der startes i forhold til apache og 24 nextcloud brugere...
# 18 brugere plus lidt overhead - derfor 24

if [ -f /etc/apache2/mods-available/mpm_prefork.conf ]; then
  cat <<EOF > /etc/apache2/mods-available/mpm_prefork.conf
<IfModule mpm_prefork_module>
    StartServers             10
    MinSpareServers          10
    MaxSpareServers          20
    MaxRequestWorkers        50
    MaxConnectionsPerChild   1000
</IfModule>
EOF
fi
#Ovenstående er testet i selvstændig mpm script. Virker

#Mangler php memory til 1GB i forhold til 18 brugere, ClamAV osv.

systemctl enable --now apache2
systemctl reload apache2

SERVER_IP=$(hostname -I | awk '{print $1}')
# vi beder systemet om  serververns ip adresse, så vi kan returnerer nedenstående oversigt

#HARDENING AF SYSTEM
sudo -u "$WEB_USER" php /var/www/nextcloud/occ security:bruteforce:reset ${SERVER_IP}

#ADMIN ACCESS:
# Liste over de 4 IP-adresser / ranges
IPS=(
  "192.168.3.20/32" #Klaus
  "192.168.3.12/32" #Maria
  "192.168.3.32/32" #Kewin
  "192.168.3.26/32" #Markus
)

# Indsæt hver IP på sit eget indeks i arrayet
for i in "${!IPS[@]}"; do
  sudo -u "$WEB_USER" php "${INSTALL_DIR}/occ" config:system:set allowed_admin_ranges "$i" --value="${IPS[$i]}"
done

systemctl enable --now clamav-daemon

# SLUT
cat <<EOF

============================================================
Nextcloud er klar til web-opsætning!
URL:            http://${SERVER_IP}/nextcloud
Database navn:  ${DB_NAME}
Database user:  ${DB_USER}
Database pass:  ${DB_PASS}
============================================================
EOF
