#!/bin/bash
set -e

# 環境変数からパスワード読み込み
if [ -f "$WORDPRESS_DB_PASSWORD_FILE" ]; then
  export WORDPRESS_DB_PASSWORD=$(cat "$WORDPRESS_DB_PASSWORD_FILE")
fi
if [ -f "$WP_ADMIN_PASSWORD_FILE" ]; then
  WP_ADMIN_PASSWORD=$(cat "$WP_ADMIN_PASSWORD_FILE")
fi
if [ -f "$WP_OTHER_ADMIN_PASSWORD_FILE" ]; then
  WP_OTHER_ADMIN_PASSWORD=$(cat "$WP_OTHER_ADMIN_PASSWORD_FILE")
fi

# WordPressの設定ファイル作成
if [ ! -f wp-config.php ]; then
  cp wp-config-sample.php wp-config.php

  sed -i "s/database_name_here/${WORDPRESS_DB_NAME}/" wp-config.php
  sed -i "s/username_here/${WORDPRESS_DB_USER}/" wp-config.php
  sed -i "s/password_here/${WORDPRESS_DB_PASSWORD}/" wp-config.php
  sed -i "s/localhost/${WORDPRESS_DB_HOST}/" wp-config.php

  # ここで必要ならWPのユーザー管理を行うスクリプトを追加可能
  # WPのCLIツールは公式イメージからしか入れづらいが、
  # ここは一旦省略。運用時に手動で設定推奨。
fi

# php-fpmをフォアグラウンドで起動
/usr/sbin/php-fpm -F
