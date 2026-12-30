FROM debian:bookworm

RUN apt-get update && \
    apt-get install -y --no-install-recommends --fix-missing \
    ca-certificates \
    php8.2-fpm \
    php-mysql \
    php-curl \
    php-gd \
    php-zip \
    php-xml \
    php-mbstring \
    php-intl \
    curl \
    mariadb-client && \
    rm -rf /var/lib/apt/lists/*

# Sürümler sabit: her build aynı sonucu verir. WP-CLI dosyası checksum ile doğrulanır
ENV WORDPRESS_VERSION=7.2
ARG WP_CLI_VERSION=3.0.1
ARG WP_CLI_SHA512=1483f4d6e463633adf961044b8dee3d231e74a5b44351cc37705ae42d48314262bd8f026218347211fab8b515d270f678d9665b97359de90c050403c70b6b66d

RUN curl -fsSL -o /usr/local/bin/wp \
    "https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar" && \
    echo "${WP_CLI_SHA512}  /usr/local/bin/wp" | sha512sum -c - && \
    chmod +x /usr/local/bin/wp

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/script.sh /usr/local/bin/script.sh

RUN chmod +x /usr/local/bin/script.sh

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/script.sh"]