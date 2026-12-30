FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    nginx \
    openssl && \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /etc/nginx/ssl

COPY conf/nginx.conf /etc/nginx/conf.d/default.conf
COPY tools/script.sh /usr/local/bin/script.sh

RUN chmod +x /usr/local/bin/script.sh

# Debian'ın 80 portunu dinleyen varsayılan sitesi ve sayfası silinir, loglar "docker logs"a yönlendirilir
RUN rm -f /etc/nginx/sites-enabled/default /var/www/html/index.nginx-debian.html && \
    ln -sf /dev/stdout /var/log/nginx/access.log && \
    ln -sf /dev/stderr /var/log/nginx/error.log

EXPOSE 443

ENTRYPOINT ["/usr/local/bin/script.sh"]
