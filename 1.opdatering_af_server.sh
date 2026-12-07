echo "[1/6] Opdaterer system og installerer pakker vi senere skal bruge..."
#opdaterer og installerer pakker og programmer - både OS og relevante
apt-get update -q
apt-get upgrade -y -q
apt-get install -y -q \
    apache2 mariadb-server unzip wget gnupg \
    libapache2-mod-php php-gd php-mysql php-curl \
    php-mbstring php-intl php-gmp php-xml php-imagick php-zip clamav clamav-daemon