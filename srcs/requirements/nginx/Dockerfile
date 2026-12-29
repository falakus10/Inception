FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y \
    nginx \
    openssl && \
    rm -rf /var/lib/apt/lists/*

# docker-compose.yml bu değeri .env dosyasından gönderir
ARG DOMAIN_NAME
RUN test -n "$DOMAIN_NAME"

RUN mkdir -p /etc/nginx/ssl

RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/inception.key \
    -out /etc/nginx/ssl/inception.crt \
    -subj "/C=TR/ST=Istanbul/L=Istanbul/O=42/OU=42/CN=${DOMAIN_NAME}"

COPY conf/nginx.conf /etc/nginx/conf.d/default.conf
RUN sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/" /etc/nginx/conf.d/default.conf

# Debian'ın 80 portunu dinleyen varsayılan sitesi silinir, loglar "docker logs"a yönlendirilir
RUN rm -f /etc/nginx/sites-enabled/default && \
    ln -sf /dev/stdout /var/log/nginx/access.log && \
    ln -sf /dev/stderr /var/log/nginx/error.log

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
