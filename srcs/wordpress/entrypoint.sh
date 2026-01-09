#!/bin/bash
set -e

mkdir -p /run/php
chown www-data:www-data /run/php

mkdir -p /var/www/wordpress
cd /var/www/wordpress

if [ ! -f "wp-settings.php" ]; then
    echo "WordPress not found. Downloading..."
    wp core download --allow-root --path=/var/www/wordpress
fi

echo "Waiting for MariaDB..."
until mariadb-admin ping -h"$WORDPRESS_DB_HOST" --user="$WORDPRESS_DB_USER" --password="$WORDPRESS_DB_PASSWORD" --silent; do
    sleep 3
done
echo "MariaDB is up!"

if [ ! -f wp-config.php ]; then
    echo "Creating wp-config.php..."
    wp config create --allow-root \
        --dbname="${WORDPRESS_DB_NAME}" \
        --dbuser="${WORDPRESS_DB_USER}" \
        --dbpass="${WORDPRESS_DB_PASSWORD}" \
        --dbhost="${WORDPRESS_DB_HOST}" \
        --skip-check

    echo "Installing WordPress core..."
    wp core install --allow-root \
        --url="${DOMAIN}" \
        --title="My Inception Site" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="admin@${DOMAIN}" \
        --skip-email

    if [ -n "$WP_OTHER_ADMIN_USER" ]; then
        echo "Creating second user..."
        wp user create --allow-root \
            "${WP_OTHER_ADMIN_USER}" "other@${DOMAIN}" \
            --user_pass="${WP_OTHER_ADMIN_PASSWORD}" \
            --role=author
    fi
fi

chown -R www-data:www-data /var/www/wordpress

echo "Starting PHP-FPM..."
exec php-fpm7.4 -F