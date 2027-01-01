COMPOSE_FILE = srcs/docker-compose.yml
ENV_FILE = srcs/.env

DATA_DIR := $(shell sed -n 's/^DATA_DIR=//p' $(ENV_FILE) 2>/dev/null | tr -d '\r')
MARIADB_DIR = $(DATA_DIR)/mariadb
WORDPRESS_DIR = $(DATA_DIR)/wordpress

all: up

check:
	@test -n "$(DATA_DIR)" || { echo "DATA_DIR is not set in $(ENV_FILE)" >&2; exit 1; }

up: check
	@mkdir -p $(MARIADB_DIR)
	@mkdir -p $(WORDPRESS_DIR)
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d --build

down:
	@docker compose -f $(COMPOSE_FILE) down

clean: down
	@docker compose -f $(COMPOSE_FILE) down --rmi all

fclean: check clean
	@docker compose -f $(COMPOSE_FILE) down -v --rmi all
	@docker run --rm -v $(DATA_DIR):/data debian:bookworm rm -rf /data/mariadb /data/wordpress
	@rmdir --ignore-fail-on-non-empty $(DATA_DIR)

re: fclean all

.PHONY: all check up down clean fclean re