NAME = inception

COMPOSE_FILE = srcs/docker-compose.yml
ENV_FILE = srcs/.env

DATA_DIR = /home/falakus/data
MARIADB_DIR = $(DATA_DIR)/mariadb
WORDPRESS_DIR = $(DATA_DIR)/wordpress

all: up

up:
	@mkdir -p $(MARIADB_DIR)
	@mkdir -p $(WORDPRESS_DIR)
	@docker compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d --build

down:
	@docker compose -f $(COMPOSE_FILE) down

clean: down
	@docker compose -f $(COMPOSE_FILE) down --rmi all

fclean: clean
	@docker compose -f $(COMPOSE_FILE) down -v --rmi all
	@docker run --rm -v $(DATA_DIR):/data debian:bookworm rm -rf /data/mariadb /data/wordpress
	@rmdir --ignore-fail-on-non-empty $(DATA_DIR)

re: fclean all

.PHONY: all up down clean fclean re