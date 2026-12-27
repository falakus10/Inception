NAME = inception

COMPOSE_FILE = srcs/docker-compose.yml
# Yalnızca varsa eklenir; git'e girmez (Docker Desktop için)
LOCAL_FILE = $(wildcard srcs/docker-compose.local.yml)
COMPOSE_FILES = -f $(COMPOSE_FILE) $(addprefix -f ,$(LOCAL_FILE))
ENV_FILE = srcs/.env

# Subject: veriler /home/login/data altında durmalı
DATA_DIR = /home/falakus/data
MARIADB_DIR = $(DATA_DIR)/mariadb
WORDPRESS_DIR = $(DATA_DIR)/wordpress

all: up

up:
	@mkdir -p $(MARIADB_DIR)
	@mkdir -p $(WORDPRESS_DIR)
	@docker-compose $(COMPOSE_FILES) --env-file $(ENV_FILE) up -d --build

down:
	@docker-compose $(COMPOSE_FILES) down

clean: down
	@docker system prune -a --force

fclean: clean
	@docker-compose $(COMPOSE_FILES) down -v
	@docker volume rm $$(docker volume ls -q) 2>/dev/null || true
	@rm -rf $(DATA_DIR)

re: fclean all

.PHONY: all up down clean fclean re