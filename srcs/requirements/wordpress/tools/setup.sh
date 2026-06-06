#!/bin/bash

set -e


until mysqladmin ping \
    -h mariadb \
    -u "${MYSQL_USER}" \
    -p"${MYSQL_PASSWORD}" \
    --silent
do
    echo "Waiting for MariaDB..."
    sleep 3
done

echo "MariaDB is ready!"

if [ ! -f "/var/www/html/wp-config.php" ]; then

    wp core download \
        --allow-root \
        --path=/var/www/html

    wp config create \
        --allow-root \
        --path=/var/www/html \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb"

    wp core install \
        --allow-root \
        --path=/var/www/html \
        --url="https://${DOMAIN_NAME}" \
        --title="${WP_TITLE}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email

    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}" \
        --allow-root \
        --path=/var/www/html
fi

sed -i 's|listen = /run/php/php8.2-fpm.sock|listen = 9000|' \
    /etc/php/8.2/fpm/pool.d/www.conf

mkdir -p /run/php

exec php-fpm8.2 -F