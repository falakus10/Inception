FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y --no-install-recommends mariadb-server && \
    rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY tools/script.sh /usr/local/bin/script.sh

# MariaDB herkesin yazabildiği ayar dosyasını yok sayar
RUN chmod 644 /etc/mysql/mariadb.conf.d/50-server.cnf && \
    chmod +x /usr/local/bin/script.sh

RUN mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld

EXPOSE 3306

ENTRYPOINT ["/usr/local/bin/script.sh"]
