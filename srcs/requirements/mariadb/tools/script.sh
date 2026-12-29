#!/bin/bash

set -e

# Bu dosya yalnızca kurulum tamamen bitince oluşur; yarım kalan kurulum tekrar denenir
READY_FILE="/var/lib/mysql/.inception_ready"

# Şifreyi /run/secrets altından okur; dosya yoksa veya boşsa kurulum durur
read_secret() {
    local file="/run/secrets/$1"
    if [ ! -f "$file" ] || [ ! -s "$file" ]; then
        echo "Secret '$1' is missing or empty." >&2
        return 1
    fi
    tr -d '\r\n' < "$file"
}

# SQL metni içindeki \ ve ' karakterlerini etkisizleştirir
sql_escape() {
    local value="$1"
    value=${value//\\/\\\\}
    value=${value//\'/\'\'}
    printf '%s' "$value"
}

if [ ! -f "$READY_FILE" ]; then
    ROOT_PASSWORD=$(read_secret db_root_password)
    USER_PASSWORD=$(read_secret db_password)

    mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null

    ROOT_PASSWORD_SQL=$(sql_escape "${ROOT_PASSWORD}")
    USER_PASSWORD_SQL=$(sql_escape "${USER_PASSWORD}")

    mysqld --user=mysql --bootstrap << EOF
USE mysql;
FLUSH PRIVILEGES;

DELETE FROM mysql.user WHERE User='';
DROP DATABASE IF EXISTS test;
DELETE FROM mysql.db WHERE Db='test' OR Db='test\_%';

ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASSWORD_SQL}';

CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${USER_PASSWORD_SQL}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

FLUSH PRIVILEGES;
EOF

    touch "$READY_FILE"
fi

exec mysqld --user=mysql --console
