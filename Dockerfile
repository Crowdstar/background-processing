ARG PHP_VERSION=8.5

FROM php:${PHP_VERSION}-fpm

COPY . /var/www/html
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/

# The official image has no "pecl" from PHP 8.6 on, so APCu (5.2.0 is the first release that builds there) is built from
# its source tarball instead. Extension mbstring (needed by PHPUnit) is no longer built into the image either.
RUN \
    apt-get update     && \
    apt-get install -y    \
        zlib1g-dev        \
        libzip-dev        \
        libonig-dev    && \
    docker-php-source extract && \
    mkdir /usr/src/php/ext/apcu && \
    curl -fsSL https://pecl.php.net/get/apcu-5.2.0.tgz | tar -xz --strip-components=1 -C /usr/src/php/ext/apcu && \
    docker-php-ext-install zip apcu && \
    (php -m | grep -qx mbstring || docker-php-ext-install mbstring) && \
    docker-php-source delete
