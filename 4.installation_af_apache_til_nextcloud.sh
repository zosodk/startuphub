INSTALL_DIR="/var/www/nextcloud"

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