# Docker base image for Laravel

A lightweight Alpine-based PHP image with everything needed to install, build and test Laravel applications in CI/CD pipelines (GitLab CI, GitHub Actions, …).

- Docker Hub: [brainbo/laravel](https://hub.docker.com/r/brainbo/laravel)
- Source: [brnbio/laravel-docker-image](https://github.com/brnbio/laravel-docker-image)

## Tags

Each PHP minor version lives in its own branch of this repository. Images are built and pushed automatically when a version tag is pushed.

| Branch | PHP | Docker tags                          |
|--------|-----|--------------------------------------|
| `8.6`  | 8.6 | `8.6.x`, `8.6`, `8`, `latest`        |
| `8.5`  | 8.5 | `8.5.x`, `8.5`                       |

Pin `8.6` (or an exact `8.6.x`) in your pipelines for reproducible builds. `latest` and `8` always follow the newest PHP version.

## What's included

- PHP 8.6 CLI (NTS) on Alpine Linux
- Composer 2
- Node.js + npm
- Git, curl, zip, unzip
- SQLite
- MySQL/MariaDB client (`mysql`, `mysqldump`)
- Timezone `Europe/Berlin`

### PHP extensions

Installed on top of the official `php` image:

- bcmath
- exif
- ftp
- gd (with JPEG and FreeType support)
- intl
- mbstring
- pcov (code coverage)
- pdo_mysql
- pdo_sqlite
- zip

Already part of the base image: ctype, curl, dom, fileinfo, iconv, json, openssl, OPcache, PDO, session, sodium, sqlite3, tokenizer, xml, xmlreader, xmlwriter, zlib, …

Run `docker run --rm brainbo/laravel:8.6 php -m` to see the full list.

## Usage

### GitLab CI

```yaml
image: brainbo/laravel:8.6

cache:
  key: ${CI_COMMIT_REF_SLUG}
  paths:
    - vendor/
    - node_modules/

stages:
  - build
  - test

build:
  stage: build
  script:
    - composer install --no-interaction --prefer-dist
    - npm ci
    - npm run build

test:
  stage: test
  services:
    - mysql:8.4
  variables:
    MYSQL_DATABASE: testing
    MYSQL_ROOT_PASSWORD: secret
    DB_CONNECTION: mysql
    DB_HOST: mysql
    DB_DATABASE: testing
    DB_USERNAME: root
    DB_PASSWORD: secret
  script:
    - composer install --no-interaction --prefer-dist
    - cp .env.example .env
    - php artisan key:generate
    - php artisan migrate --force
    - php artisan test --coverage --min=80
```

### GitHub Actions

```yaml
jobs:
  test:
    runs-on: ubuntu-latest
    container: brainbo/laravel:8.6

    steps:
      - uses: actions/checkout@v4

      - name: Install dependencies
        run: |
          composer install --no-interaction --prefer-dist
          npm ci
          npm run build

      - name: Run tests
        run: |
          cp .env.example .env
          php artisan key:generate
          php artisan test --coverage
```

### Locally

Run a one-off command against your project:

```bash
docker run --rm -it -v "$PWD":/app -w /app brainbo/laravel:8.6 composer install
docker run --rm -it -v "$PWD":/app -w /app brainbo/laravel:8.6 php artisan test
```

### As a base image

```dockerfile
FROM brainbo/laravel:8.6

WORKDIR /app
COPY . .

RUN composer install --no-dev --optimize-autoloader \
    && npm ci \
    && npm run build
```

## Configuration

### Timezone

The container timezone defaults to `Europe/Berlin`. Override it with the `TZ` environment variable:

```bash
docker run --rm -e TZ=UTC brainbo/laravel:8.6 date
```

### Code coverage

pcov is installed and enabled, so `php artisan test --coverage` or `vendor/bin/pest --coverage` work out of the box. Xdebug is not included.

### Image size and security

Build tools (gcc, make, autoconf, …) are removed after the PHP extensions are compiled, and Alpine's bundled npm is replaced with the latest npm release. This keeps the image small and reduces the number of known vulnerabilities. If you need to compile native extensions or node modules, install the tools in your own stage:

```bash
apk add --no-cache $PHPIZE_DEPS
```

## Notes for PHP 8.6

- The image is based on `php:8.6-nts-alpine`. Since 8.6 the plain `php:8.6-alpine` tag is thread-safe (ZTS); the NTS variant keeps the behaviour of earlier versions.
- `mbstring` is no longer compiled into the official base image and is installed explicitly.
- PECL is no longer shipped with the official image, so extensions are installed with [PIE](https://github.com/php/pie).
- pcov has no tagged release supporting PHP 8.6 yet and is pinned to a commit on its `develop` branch.

## Releasing

1. Commit changes to the branch of the PHP version (e.g. `8.6`).
2. Tag the commit with the version and push the tag:

   ```bash
   git tag 8.6.0 8.6
   git push origin 8.6.0
   ```

GitHub Actions builds the image and pushes the tags listed above. A tag only triggers a build when it matches the branch's version (`8.6.x` on `8.6`, `8.5.x` on `8.5`).

## License

[MIT](https://github.com/brnbio/laravel-docker-image/blob/8.6/LICENSE)
