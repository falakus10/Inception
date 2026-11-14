NAME = inception

COMPOSE_FILE = srcs/docker-compose.yml
ENV_FILE = srcs/.env

# Depolama yolunu sgoinfre olarak güncelledik
DATA_DIR = /sgoinfre/falakus/data
MARIADB_DIR = $(DATA_DIR)/mariadb
WORDPRESS_DIR = $(DATA_DIR)/wordpress

all: up

up:
	@mkdir -p $(MARIADB_DIR)
	@mkdir -p $(WORDPRESS_DIR)
	@docker-compose -f $(COMPOSE_FILE) --env-file $(ENV_FILE) up -d --build

down:
	@docker-compose -f $(COMPOSE_FILE) down

clean: down
	@docker system prune -a --force

fclean: clean
	@docker-compose -f $(COMPOSE_FILE) down -v
	@docker volume rm $$(docker volume ls -q) 2>/dev/null || true
	@rm -rf $(DATA_DIR)

re: fclean all

.PHONY: all up down clean fclean re