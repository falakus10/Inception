# Developer documentation

## Set up the environment

### Prerequisites

- A Linux virtual machine
- Docker, with the Compose plugin (`docker compose`)
- `make`
- This line in `/etc/hosts`: `127.0.0.1 falakus.42.fr`

### Configuration and passwords

Git ignores `srcs/.env` and `secrets/`; never commit them.

Create `srcs/.env` with your own values:

```sh
DOMAIN_NAME=falakus.42.fr
DATA_DIR=/home/falakus/data

MYSQL_DATABASE=wordpress
MYSQL_USER=<database user>

WP_ADMIN_USER=<administrator name>
WP_ADMIN_EMAIL=<email>

WP_USER=<second user name>
WP_USER_EMAIL=<different email>
```

- `DATA_DIR` is where the two volumes store their data. The Makefile and `docker-compose.yml` both read it from this file. Use an absolute path without quotes or spaces.
- The administrator name must not contain `admin` or `administrator`, in any letter case.
- The two email addresses must be different.
- Put a value in single quotes if it contains spaces, `#` or `$`.

Create the `secrets` directory in the root of the repository, with one password per file and no quotes:

| File | Password of | Used by |
| --- | --- | --- |
| `secrets/db_root_password.txt` | MariaDB `root` | `mariadb` |
| `secrets/db_password.txt` | `MYSQL_USER` | `mariadb`, `wordpress` |
| `secrets/wp_admin_password.txt` | `WP_ADMIN_USER` | `wordpress` |
| `secrets/wp_user_password.txt` | `WP_USER` | `wordpress` |

Compose mounts them in the containers as `/run/secrets/<name>`, without the `.txt` extension. If a file is empty, the setup stops with a message in `docker logs`.

The nginx container also receives `DOMAIN_NAME` and uses it for `server_name` and for the certificate. The certificate and its private key are created when the container starts for the first time, so they are not in the image. A new container gets a new certificate. After changing the domain, run `make` again and update `/etc/hosts`. An existing WordPress installation keeps its old address.

### Configuration files

| File | Purpose |
| --- | --- |
| `srcs/docker-compose.yml` | Services, network, volumes, secrets |
| `srcs/requirements/nginx/conf/nginx.conf` | HTTPS server and FastCGI |
| `srcs/requirements/nginx/tools/script.sh` | Certificate and domain name |
| `srcs/requirements/wordpress/conf/www.conf` | php-fpm pool and PHP limits |
| `srcs/requirements/wordpress/tools/script.sh` | WordPress installation |
| `srcs/requirements/mariadb/conf/50-server.cnf` | MariaDB server |
| `srcs/requirements/mariadb/tools/script.sh` | Database and user creation |

The upload limit is 64 MB. It is set in both `nginx.conf` and `www.conf`; keep the two values equal.

### Pinned versions

The WordPress and WP-CLI versions are set in `srcs/requirements/wordpress/Dockerfile`. The build checks the SHA-512 sum of WP-CLI, so change `WP_CLI_VERSION` and `WP_CLI_SHA512` together. `WORDPRESS_VERSION` applies only to a new installation; an existing site is updated from its administration panel.

## Build and launch

| Command | Effect |
| --- | --- |
| `make` or `make up` | Creates the data directories, builds the images and starts the containers |
| `make down` | Removes the containers and the network |
| `make clean` | Same as `down`, and also removes the images |
| `make fclean` | Same as `clean`, and also **deletes the volumes and all data** |
| `make re` | Runs `fclean`, then `make`: **all data is lost** |

The containers start in order: WordPress waits until MariaDB is healthy, and nginx waits until WordPress is healthy. The first `make` therefore ends only when the WordPress installation is finished. If it takes too long, read `docker logs mariadb` and `docker logs wordpress`.

The data files belong to the container users, so `make fclean` deletes them from a temporary `debian:bookworm` container that runs as root. `sudo` is not needed, but Docker downloads this image if it is missing.

To use Docker Compose directly:

```sh
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
```

This command does not create the data directories. Run `mkdir -p /home/falakus/data/mariadb /home/falakus/data/wordpress` first.

If `srcs/docker-compose.local.yml` exists, the Makefile also loads it. It is an optional, ignored file for machine-specific settings.

## Manage containers and volumes

```sh
docker ps                                       # container status
docker logs -f wordpress                        # follow the logs of a service
docker exec -it wordpress bash                  # open a shell
docker exec -it mariadb mariadb -u root -p      # open the database
docker exec wordpress wp user list --allow-root --path=/var/www/html
docker exec nginx nginx -t                      # check the nginx configuration
docker network inspect srcs_inception_net
docker volume ls
docker volume inspect srcs_mariadb_data srcs_wordpress_data
```

After changing a Dockerfile, a script or a configuration file, run `make` again to rebuild.

## Data storage and persistence

| Volume | Path in the container | Path on the host |
| --- | --- | --- |
| `srcs_mariadb_data` | `/var/lib/mysql` | `/home/falakus/data/mariadb` |
| `srcs_wordpress_data` | `/var/www/html` (`wordpress` and `nginx`) | `/home/falakus/data/wordpress` |

The data stays on the host after `make down`, `make clean` and a reboot. Only `make fclean` and `make re` delete it.

The setup scripts skip the work that is already done:

- MariaDB is configured only if `/var/lib/mysql/.inception_ready` does not exist. The script creates this file when the setup is complete.
- WordPress is downloaded only if `wp-config.php` does not exist, and installed only if the database does not contain a site yet.

For this reason, changing the passwords in `secrets/` has no effect on an existing installation.
