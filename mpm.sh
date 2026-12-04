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
