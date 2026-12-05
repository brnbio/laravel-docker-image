FROM php:8.6-nts-alpine

ENV TZ="Europe/Berlin"

RUN apk add --no-cache \
    $PHPIZE_DEPS \
    linux-headers \
    openssl-dev\
    curl \
    curl-dev \
    git \
    zip  \
    unzip \
    sqlite \
    sqlite-dev \
    nodejs \
    npm \
    libxml2-dev \
    libzip-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    icu-dev \
    oniguruma-dev \
    mysql-client

RUN docker-php-ext-configure gd --with-jpeg --with-freetype

RUN docker-php-ext-install \
    bcmath \
    exif \
    ftp \
    gd \
    intl \
    mbstring \
    pdo_mysql \
    pdo_sqlite \
    zip

COPY --from=ghcr.io/php/pie:bin /pie /usr/bin/pie

# pcov has no PHP 8.6 compatible release yet, pin develop until one is tagged
RUN pie install pecl/pcov:dev-develop#3795c08561d69ca7f55f693492de59a65a6a182d

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
