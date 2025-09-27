#!/bin/bash
set -e

# 初回起動時だけ初期化スクリプトを実行
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing database..."
    mariadbd --bootstrap < /init.sql
fi

echo "Starting MariaDB..."
exec mariadbd
