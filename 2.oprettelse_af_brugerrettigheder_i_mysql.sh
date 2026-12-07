# --- vars ---
DB_NAME="nextcloud"
DB_USER="nextclouduser"
DB_PASS="!Gruppe1?"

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