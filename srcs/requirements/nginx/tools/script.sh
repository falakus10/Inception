#!/bin/bash

set -e

if [ -z "$DOMAIN_NAME" ]; then
    echo "DOMAIN_NAME is not set." >&2
    exit 1
fi

# Özel anahtar imajda kalmasın diye sertifika container ilk başladığında üretilir
if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/C=TR/ST=Istanbul/L=Istanbul/O=42/OU=42/CN=${DOMAIN_NAME}" \
        -addext "subjectAltName=DNS:${DOMAIN_NAME}"
fi

sed -i "s/__DOMAIN_NAME__/${DOMAIN_NAME}/" /etc/nginx/conf.d/default.conf

exec nginx -g "daemon off;"
