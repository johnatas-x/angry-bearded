#!/usr/bin/env bash
# Runs tests/integration.sh in Docker for a given PHP version.
#
# Usage: tests/docker.sh <php-version> <drupal-constraint>
# Env (forwarded): DRUSH, EXTRA_REQS, COMPOSER_NO_SECURITY_BLOCKING
set -euo pipefail

PHP=${1:?Usage: $0 <php-version> <drupal-constraint>}
DRUPAL=${2:?Usage: $0 <php-version> <drupal-constraint>}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
IMAGE="angry-bearded-test:php$PHP"

docker build -q --pull -t "$IMAGE" --build-arg PHP="$PHP" - <<'DOCKERFILE' >/dev/null
ARG PHP
FROM php:${PHP}-cli-alpine
RUN apk add --no-cache bash git unzip libzip-dev libpng-dev icu-dev \
 && docker-php-ext-install -j4 bcmath gd intl zip \
 && echo "memory_limit=-1" > /usr/local/etc/php/conf.d/memory.ini \
 && git config --global --add safe.directory '*'
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer
DOCKERFILE

docker run --rm -e DRUSH="${DRUSH:-}" -e EXTRA_REQS="${EXTRA_REQS:-}" \
  -e COMPOSER_NO_SECURITY_BLOCKING="${COMPOSER_NO_SECURITY_BLOCKING:-}" -e COMPOSER_ALLOW_SUPERUSER=1 \
  -v "$ROOT:/package:ro" -v "${COMPOSER_CACHE_DIR:-$HOME/.cache/composer}:/root/.cache/composer" \
  "$IMAGE" bash /package/tests/integration.sh "$DRUPAL" /tmp/work
