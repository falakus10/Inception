#!/bin/bash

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

    wp core download --allow-root

    wp config create \
        --allow-root \
        --dbname=${MYSQL_DATABASE} \
        --dbuser=${MYSQL_USER} \
        --dbpass=${MYSQL_PASSWORD} \
        --dbhost=mariadb:3306

    wp core install \
        --allow-root \
        --url=${DOMAIN_NAME} \
        --title="Inception WordPress" \
        --admin_user=${WP_ADMIN_USER} \
        --admin_password=${WP_ADMIN_PASSWORD} \
        --admin_email=${WP_ADMIN_EMAIL}

    wp user create \
        ${WP_USER} \
        ${WP_USER_EMAIL} \
        --user_pass=${WP_USER_PASSWORD} \
        --role=author \
        --allow-root
fi

exec php-fpm8.2 -F