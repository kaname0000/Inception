#!/bin/sh
set -e

DATA_DIR="/var/lib/mysql"

mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld
chown -R mysql:mysql "$DATA_DIR"
chmod 750 "$DATA_DIR"

if [ ! -d "$DATA_DIR/${SQL_DATABASE}" ]; then
    mariadb-install-db --user=mysql --datadir=$DATA_DIR --skip-test-db
    mysqld_safe --user=mysql --skip-networking --socket=/run/mysqld/mysqld.sock &
    pid="$!"
    i=0
    until mariadb-admin ping --socket=/run/mysqld/mysqld.sock --silent; do
        i=$((i+1)); [ $i -gt 60 ] && echo "bootstrap timeout" && exit 1
        sleep 1
    done

    mariadb -uroot --socket=/run/mysqld/mysqld.sock <<-EOSQL
        CREATE DATABASE IF NOT EXISTS \`${SQL_DATABASE}\`;
        CREATE USER IF NOT EXISTS \`${SQL_USER}\`@'%' IDENTIFIED BY '${SQL_PASSWORD}';
        GRANT ALL PRIVILEGES ON \`${SQL_DATABASE}\`.* TO \`${SQL_USER}\`@'%';
        ALTER USER 'root'@'localhost' IDENTIFIED BY '${SQL_ROOT_PASSWORD}';
        FLUSH PRIVILEGES;
EOSQL

    mariadb-admin -uroot --socket=/run/mysqld/mysqld.sock shutdown
    wait "$pid"
fi

exec /usr/sbin/mariadbd --user=mysql --bind-address=0.0.0.0