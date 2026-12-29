# User documentation

This guide is for the people who use or administer the website.

## Services

| Service | What it does |
| --- | --- |
| nginx | Receives the visitors over HTTPS |
| WordPress | Runs the website and its administration panel |
| MariaDB | Stores posts, comments, users and settings |

## Start and stop

Run these commands from the root of the project:

| Command | Effect |
| --- | --- |
| `make` | Builds and starts the project |
| `make down` | Stops the project and keeps the data |

The first start takes longer because WordPress is downloaded and installed. The site is available when the `make` command ends.

**Warning:** `make fclean` and `make re` permanently delete the website and the database.

## Access the website

- Website: <https://falakus.42.fr>
- Administration panel: <https://falakus.42.fr/wp-admin>

The browser shows a security warning because the certificate is self-signed. This is expected; accept it to continue. The address must start with `https://`, because port 80 is closed.

If the address is not found, check that `/etc/hosts` contains `127.0.0.1 falakus.42.fr`.

## Credentials

User names are in the file `srcs/.env`. Each password is in its own file in the `secrets` directory. Do not share these files or add them to Git.

| Account | User name | Password file |
| --- | --- | --- |
| WordPress administrator | `WP_ADMIN_USER` | `secrets/wp_admin_password.txt` |
| WordPress author | `WP_USER` | `secrets/wp_user_password.txt` |
| Database account used by WordPress | `MYSQL_USER` | `secrets/db_password.txt` |
| Database administrator | `root` | `secrets/db_root_password.txt` |

These values are used only during the first installation. Editing the files later does not change an existing password. To change a WordPress password, use **Users** in the administration panel.

## Check that everything works

```sh
docker ps
```

`nginx`, `wordpress` and `mariadb` must all have the status `Up`, and `wordpress` and `mariadb` must also show `(healthy)`. If one of them is missing or shows `Restarting` or `(unhealthy)`, read its messages:

```sh
docker logs nginx
docker logs wordpress
docker logs mariadb
```
