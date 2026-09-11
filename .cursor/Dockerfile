FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# System toolchain plus the PHP 8.3 runtime and MariaDB this site targets on Hostinger.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        sudo \
        php8.3-cli \
        php8.3-mysql \
        php8.3-mbstring \
        php8.3-xml \
        php8.3-curl \
        mariadb-server \
        mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# PDO/mysqli treat host "localhost" as a socket connection (as the app config does),
# so point the default socket at the path MariaDB actually uses at runtime.
RUN printf 'pdo_mysql.default_socket=/run/mysqld/mysqld.sock\nmysqli.default_socket=/run/mysqld/mysqld.sock\n' \
        > /etc/php/8.3/cli/conf.d/99-vm-mysql-socket.ini

# The agent runs as the pre-existing "ubuntu" user; give it passwordless sudo so the
# start script can manage the local MariaDB service.
RUN echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/90-ubuntu \
    && chmod 0440 /etc/sudoers.d/90-ubuntu

USER ubuntu
