#!/bin/bash
exec > >(tee -a /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1
echo "[INFO] Starting bootstrap process..."

if ! command -v apache2 &>/dev/null; then
    apt-get update -y
    apt-get install -y apache2
fi

sed -i "s/Listen 80/Listen ${WEB_PORT}/" /etc/apache2/ports.conf
mkdir -p ${DOC_ROOT}

cat <<HTML > ${DOC_ROOT}/index.html
<!DOCTYPE html>
<html>
<body>
    <h1>AWS Infrastructure Deployed via Terraform</h1>
    <p><strong>Student:</strong> ${STUDENT}</p>
    <p><strong>Port:</strong> ${WEB_PORT}</p>
    <p><strong>Doc Root:</strong> ${DOC_ROOT}</p>
</body>
</html>
HTML

chown -R www-data:www-data ${DOC_ROOT}
VHOST_CONF="/etc/apache2/sites-available/custom-site.conf"
cat <<VHOST > $VHOST_CONF
<VirtualHost *:${WEB_PORT}>
    ServerName ${SERVER_NAME}
    DocumentRoot ${DOC_ROOT}
    <Directory ${DOC_ROOT}>
        AllowOverride None
        Require all granted
    </Directory>
</VirtualHost>
VHOST

a2dissite 000-default.conf
a2ensite custom-site.conf
systemctl restart apache2
echo "[INFO] Bootstrap complete!"
