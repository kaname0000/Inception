#!/bin/bash
set -e

# MariaDBをバックグラウンドで起動
/usr/bin/mysqld_safe &

# 5秒待つ（起動待機）
sleep 5

# root パスワードセット
if [ -f "$MYSQL_ROOT_PASSWORD_FILE" ]; then
  MYSQL_ROOT_PASSWORD=$(cat "$MYSQL_ROOT_PASSWORD_FILE")
fi

# ユーザーとDBの作成およびパスワードセット
mysql --protocol=socket -uroot <<-EOSQL
  ALTER USER 'root'@'localhost' IDENTIFIED BY '${MYSQL_ROOT_PASSWORD}';
  CREATE DATABASE IF NOT EXISTS ${MYSQL_DATABASE};
  CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${MYSQL_PASSWORD}';
  GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${MYSQL_USER}'@'%';
  FLUSH PRIVILEGES;

  # WordPress管理者ユーザー2名を作る（例: wpmanager1, wpmanager2）
  CREATE USER IF NOT EXISTS '${WP_ADMIN_USER}'@'%' IDENTIFIED BY '${WP_ADMIN_PASSWORD}';
  GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${WP_ADMIN_USER}'@'%';

  CREATE USER IF NOT EXISTS '${WP_OTHER_ADMIN_USER}'@'%' IDENTIFIED BY '${WP_OTHER_ADMIN_PASSWORD}';
  GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO '${WP_OTHER_ADMIN_USER}'@'%';
EOSQL

wait
# mysqldをフォアグラウンドで起動
exec /usr/sbin/mysqld --skip-networking=0 --console
