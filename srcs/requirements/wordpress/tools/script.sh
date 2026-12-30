#!/bin/bash

set -e

# Şifreyi /run/secrets altından okur; dosya yoksa veya boşsa kurulum durur
read_secret() {
    local file="/run/secrets/$1"
    if [ ! -f "$file" ] || [ ! -s "$file" ]; then
        echo "Secret '$1' is missing or empty." >&2
        return 1
    fi
    tr -d '\r\n' < "$file"
}

DB_PASSWORD=$(read_secret db_password)
WP_ADMIN_PASSWORD=$(read_secret wp_admin_password)
WP_USER_PASSWORD=$(read_secret wp_user_password)

cd /var/www/html
mkdir -p /run/php

tries=0
max_tries=30

while ! mariadb-admin ping -h mariadb --silent; do
    tries=$((tries + 1))
    if [ "$tries" -ge "$max_tries" ]; then
        echo "MariaDB is not reachable after $max_tries attempts, exiting." >&2
        exit 1
    fi
    echo "Can't connect MariaDB server, waiting... ($tries/$max_tries)"
    sleep 2
done

if [ ! -f /var/www/html/wp-config.php ]; then

    # wp-config.php yalnızca indirme başarılıysa oluşur
    wp core download --version="${WORDPRESS_VERSION}" --force --allow-root
    wp config create \
        --allow-root \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost=mariadb:3306
fi

if ! wp core is-installed --allow-root; then
    wp core install \
        --allow-root \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception WordPress" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}"
fi

if ! wp user get "${WP_USER}" --allow-root > /dev/null 2>&1; then
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=author \
        --allow-root
fi

# php-fpm www-data ile çalışır; dosyalara yazabilmesi gerekir
chown -R www-data:www-data /var/www/html

exec php-fpm8.2 -F