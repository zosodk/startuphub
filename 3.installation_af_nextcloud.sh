INSTALL_DIR="/var/www/nextcloud"
TMP_DIR="/var/tmp/nextcloud-install"
WEB_USER="www-data"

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
chown -R $WEB_USER:$WEB_USER "$INSTALL_DIR"