FROM debian:bullseye

RUN apt update -y && apt upgrade -y
RUN apt-get install mariadb-server -y

COPY 50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY init-db.sh /init-db.sh

RUN chmod +x /init-db.sh

CMD ["/init-db.sh"]
