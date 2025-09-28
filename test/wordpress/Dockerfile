FROM debian:bullseye

RUN apt-get update && apt-get install -y \
    php-fpm php-mysql curl unzip && rm -rf /var/lib/apt/lists/*

WORKDIR /var/www/html

# WordPress公式サイトから最新安定版をダウンロード
RUN curl -o wordpress.tar.gz https://ja.wordpress.org/latest-ja.tar.gz \
    && tar -xzf wordpress.tar.gz --strip-components=1 \
    && rm wordpress.tar.gz \
    && chown -R www-data:www-data /var/www/html

COPY entrypoint.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 9000

ENTRYPOINT ["entrypoint.sh"]

