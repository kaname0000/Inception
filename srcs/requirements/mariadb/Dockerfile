# AlpineやDebianが指定可なので、Debianで作る例
FROM debian:bullseye

# 必要なパッケージインストール
RUN apt-get update && \
    apt-get install -y mariadb-server && \
    rm -rf /var/lib/apt/lists/*

# DB用の起動スクリプトをコピー
COPY ./init.sh /init.sh
RUN chmod +x /init.sh

RUN mkdir -p /var/lib/mysql && chown -R mysql:mysql /var/lib/mysql

# 起動時に実行されるコマンド
ENTRYPOINT ["/init.sh"]
