WEB_USER="www-data"
INSTALL_DIR="/var/www/nextcloud"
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