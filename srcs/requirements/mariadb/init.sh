#!/bin/bash
set -e

if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing database..."
    chown -R mysql:mysql /var/lib/mysql
    sudo -u mysql mariadbd --bootstrap < /init.sql
fi

echo "Starting MariaDB..."
exec mariadbd
