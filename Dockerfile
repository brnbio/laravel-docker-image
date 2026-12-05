FROM php:8.6-nts-alpine

ENV TZ="Europe/Berlin"

RUN apk upgrade --no-cache \
    && apk add --no-cache \
    curl \
    git \
    zip \
    unzip \
    sqlite \
    nodejs \
    mysql-client

# Replace Alpine's npm with the latest release, its bundled dependencies lag behind security fixes
RUN apk add --no-cache --virtual .npm-bootstrap npm \
    && npm install -g npm@latest \
    && apk del .npm-bootstrap \
    && rm -rf /root/.npm

# pcov has no PHP 8.6 compatible release yet, pin develop until one is tagged
RUN --mount=type=bind,from=ghcr.io/php/pie:bin,source=/pie,target=/usr/bin/pie \
    apk add --no-cache --virtual .build-deps \
    $PHPIZE_DEPS \
    linux-headers \
    openssl-dev \
    curl-dev \
    sqlite-dev \
    libxml2-dev \
    libzip-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    icu-dev \
    oniguruma-dev \
    && docker-php-ext-configure gd --with-jpeg --with-freetype \
    && docker-php-ext-install -j"$(nproc)" \
    bcmath \
    exif \
    ftp \
    gd \
    intl \
    mbstring \
    pdo_mysql \
    pdo_sqlite \
    zip \
    && pie install pecl/pcov:dev-develop#3795c08561d69ca7f55f693492de59a65a6a182d \
    && runDeps="$( \
    scanelf --needed --nobanner --format '%n#p' --recursive /usr/local/lib/php/extensions \
    | tr ',' '\n' \
    | sort -u \
    | awk 'system("[ -e /usr/local/lib/" $1 " ]") == 0 { next } { print "so:" $1 }' \
    )" \
    && apk add --no-cache --virtual .php-ext-rundeps $runDeps \
    && apk del .build-deps \
    && docker-php-source delete \
    && rm -rf /root/.pie /tmp/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
