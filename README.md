*This project has been created as part of the 42 curriculum by falakus.*

# Inception

## Description

Inception is a system administration project. Its goal is to build a small web infrastructure with Docker Compose, where every service runs in its own container built from a custom Dockerfile.

The stack serves a WordPress website over HTTPS and is made of three services:

| Service | Role | Port |
| --- | --- | --- |
| `nginx` | Only entry point, terminates TLS (TLSv1.2 / TLSv1.3) | 443, published on the host |
| `wordpress` | WordPress with php-fpm, without a web server | 9000, internal only |
| `mariadb` | Database used by WordPress | 3306, internal only |

```
browser --443/HTTPS--> nginx --9000/FastCGI--> wordpress --3306/SQL--> mariadb
```

## Instructions

Requirements: a Linux virtual machine with Docker, the `docker compose` plugin and `make`.

1. Point the domain to the machine by adding this line to `/etc/hosts`:

   ```
   127.0.0.1 falakus.42.fr
   ```

2. Create `srcs/.env` (settings) and the four password files in `secrets/`. They are not in the repository. The full list is in [DEV_DOC.md](DEV_DOC.md).

3. Build and start everything from the root of the repository:

   ```sh
   make
   ```

4. Open <https://falakus.42.fr>. The certificate is self-signed, so the browser shows a warning.

`make down` stops the project. See [USER_DOC.md](USER_DOC.md) for daily use and [DEV_DOC.md](DEV_DOC.md) for development.

## Project description

### Use of Docker and sources

Docker Compose builds the three images, then creates the network, the volumes and the containers. All images start from `debian:bookworm`; no ready-made service image is used.

```
Makefile                      build, start, stop and clean commands
srcs/docker-compose.yml       services, network, volumes and secrets
srcs/requirements/nginx/      Dockerfile, server configuration and setup script
srcs/requirements/wordpress/  Dockerfile, php-fpm pool and setup script
srcs/requirements/mariadb/    Dockerfile, server configuration and setup script
```

### Main design choices

- **One process per container.** The setup scripts end with `exec`, so the service becomes PID 1 and receives stop signals directly.
- **Setup runs once.** The scripts check whether the installation is already done, so a restart keeps the existing data. If a setup step fails, the container exits and Docker restarts it to try again.
- **A single entry point.** Only nginx publishes a port. WordPress and MariaDB are reachable only from the Docker network.
- **No password or private key in the images or in Git.** The TLS key is created when the nginx container first starts. Passwords are Docker secrets, read from files in `secrets/`, which Git ignores.
- **Each container gets only what it needs.** nginx receives no password, WordPress does not receive the database root password, and MariaDB does not receive the WordPress account passwords.

### Virtual Machines vs Docker

A virtual machine runs a complete operating system with its own kernel. It is strongly isolated, but it is larger and slower to start. A container shares the kernel of the host and only packages the application and its dependencies, so it is lighter and faster to start, with weaker isolation. This project uses both: the virtual machine isolates the whole project, and Docker separates the services inside it.

### Secrets vs Environment Variables

Environment variables are simple to use, but anyone who can run `docker inspect` can read them, and child processes inherit them. Docker secrets are mounted as files in `/run/secrets` and do not appear in the environment or in `docker inspect`. This project uses both: `srcs/.env` holds the settings that are not confidential, such as the domain and the user names, and the four passwords are secrets. Without Swarm, Compose does not encrypt the secret files on the host, so access to the `secrets/` directory must still be limited.

### Docker Network vs Host Network

With the host network, a container uses the network of the host directly: there is no isolation and services can conflict over ports. With a Docker bridge network, containers have their own network and find each other by service name, and only published ports are reachable from outside. This project uses a bridge network called `inception_net`.

### Docker Volumes vs Bind Mounts

A bind mount links a host path directly into a container, so it depends on the directory layout of the host. A named volume is created and managed by Docker, and can be listed, inspected and removed with `docker volume`. This project uses two named volumes, one for the database and one for the website files. The subject also requires the data to be in `/home/falakus/data`, but by default Docker stores volumes in its own directory. For this reason, the `local` driver has a `device` path. Internally it uses a bind option to reach that directory, but the services do not mount a host path: they mount a named volume that Docker manages, and `docker inspect` shows its type as `volume`.

## Resources

- [Docker documentation](https://docs.docker.com/)
- [Compose file reference](https://docs.docker.com/reference/compose-file/)
- [Dockerfile best practices](https://docs.docker.com/build/building/best-practices/)
- [nginx documentation](https://nginx.org/en/docs/)
- [PHP-FPM configuration](https://www.php.net/manual/en/install.fpm.configuration.php)
- [WP-CLI commands](https://developer.wordpress.org/cli/commands/)
- [MariaDB documentation](https://mariadb.com/docs/)

### Use of AI

Claude (Anthropic) was used for the following tasks:

- **Review:** comparing the project with the subject and listing the errors found.
- **Corrections:** fixing the selected errors in the Makefile, the Compose file, the Dockerfiles, the configuration files and the setup scripts.
- **Testing:** building and running the stack to check the corrections.
- **Documentation:** writing `README.md`, `USER_DOC.md` and `DEV_DOC.md`.
