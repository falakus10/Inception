COMPOSE_FILE = srcs/docker-compose.yml
# Yalnızca varsa eklenir; git'e girmez (Docker Desktop için)
LOCAL_FILE = $(wildcard srcs/docker-compose.local.yml)
COMPOSE_FILES = -f $(COMPOSE_FILE) $(addprefix -f ,$(LOCAL_FILE))
ENV_FILE = srcs/.env

# Subject: veriler /home/login/data altında durmalı. Yol yalnızca .env içinde yazılı
DATA_DIR := $(shell sed -n 's/^DATA_DIR=//p' $(ENV_FILE) 2>/dev/null | tr -d '\r')
MARIADB_DIR = $(DATA_DIR)/mariadb
WORDPRESS_DIR = $(DATA_DIR)/wordpress

all: up

check:
	@test -n "$(DATA_DIR)" || { echo "DATA_DIR is not set in $(ENV_FILE)" >&2; exit 1; }

up: check
	@mkdir -p $(MARIADB_DIR)
	@mkdir -p $(WORDPRESS_DIR)
	@docker compose $(COMPOSE_FILES) --env-file $(ENV_FILE) up -d --build

down:
	@docker compose $(COMPOSE_FILES) down

clean: down
	@docker compose $(COMPOSE_FILES) down --rmi all

# Veriler container kullanıcılarına ait; sudo gerekmesin diye root yetkili geçici container siler
fclean: check clean
	@docker compose $(COMPOSE_FILES) down -v --rmi all
	@docker run --rm -v $(DATA_DIR):/data debian:bookworm rm -rf /data/mariadb /data/wordpress
	@rmdir --ignore-fail-on-non-empty $(DATA_DIR)

re: fclean all

.PHONY: all check up down clean fclean re