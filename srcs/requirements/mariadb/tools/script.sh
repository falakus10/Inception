#!/bin/bash

set -e

# Bu dosya yalnızca kurulum tamamen bitince oluşur; yarım kalan kurulum tekrar denenir
READY_FILE="/var/lib/mysql/.inception_ready"

# SQL metni içindeki \ ve ' karakterlerini etkisizleştirir
sql_escape() {
    local value="$1"
    value=${value//\\/\\\\}
    value=${value//\'/\'\'}
    printf '%s' "$value"
}

if [ ! -f "$READY_FILE" ]; then
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql > /dev/null

    ROOT_PASSWORD_SQL=$(sql_escape "${MYSQL_ROOT_PASSWORD}")
    USER_PASSWORD_SQL=$(sql_escape "${MYSQL_PASSWORD}")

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
