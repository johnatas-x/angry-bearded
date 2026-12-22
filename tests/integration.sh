#!/usr/bin/env bash
# Integration test: installs this package in a fresh Drupal project, then
# checks GrumPHP passes on clean code and catches known violations.
#
# Usage: tests/integration.sh <drupal-constraint> [work-dir]
# Env:
#   DRUSH       Drush constraint to install (optional, e.g. "^13").
#   EXTRA_REQS  Extra dev requirements, as documented in README.md.
#   COMPOSER_NO_SECURITY_BLOCKING  Set for EOL Drupal minors: installs and ignores their advisories.
set -euo pipefail

DRUPAL=${1:?Usage: $0 <drupal-constraint> [work-dir]}
WORK=${2:-$(mktemp -d)}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
EXTRA_REQS=${EXTRA_REQS:-}
SITE="$WORK/site"
FAILED=0

step() { printf '\n\033[1m### %s\033[0m\n' "$*"; }
fail() { printf '\033[31mFAIL: %s\033[0m\n' "$*"; FAILED=1; }
pass() { printf '\033[32mPASS: %s\033[0m\n' "$*"; }

step "Create Drupal $DRUPAL project in $SITE"
rm -rf "$SITE" && mkdir -p "$SITE" && cd "$SITE"
cat > composer.json <<JSON
{
  "name": "angry-bearded/test-site",
  "description": "Angry bearded integration test site.",
  "type": "project",
  "license": "GPL-2.0-or-later",
  "repositories": [
    {"type": "path", "url": "$ROOT", "options": {"symlink": false, "versions": {"johnatas-x/angry-bearded": "99.0.0"}}},
    {"type": "composer", "url": "https://packages.drupal.org/8"}
  ],
  "minimum-stability": "stable",
  "prefer-stable": true,
  "config": {
    "allow-plugins": {
      "composer/installers": true,
      "dealerdirect/phpcodesniffer-composer-installer": true,
      "drupal/core-composer-scaffold": true,
      "ergebnis/composer-normalize": true,
      "php-http/discovery": true,
      "phpro/grumphp": true,
      "phpstan/extension-installer": true,
      "symfony/runtime": true,
      "tbachert/spi": true
    }
  },
  "extra": {
    "drupal-scaffold": {
      "allowed-packages": ["johnatas-x/angry-bearded"],
      "locations": {"web-root": "web/"}
    },
    "installer-paths": {
      "web/core": ["type:drupal-core"],
      "web/modules/contrib/{\$name}": ["type:drupal-module"],
      "web/themes/contrib/{\$name}": ["type:drupal-theme"]
    }
  }
}
JSON
case "$DRUPAL" in *@*) composer config minimum-stability "${DRUPAL#*@}" ;; esac
composer require -n --no-progress composer/installers \
  "drupal/core-composer-scaffold:${DRUPAL%@*}" "drupal/core-recommended:${DRUPAL%@*}" \
  ${DRUSH:+"drush/drush:$DRUSH"}

step "Require angry-bearded (README instructions)"
# shellcheck disable=SC2086
composer require -n --no-progress --dev -W johnatas-x/angry-bearded:99.0.0 $EXTRA_REQS
if [ -n "${COMPOSER_NO_SECURITY_BLOCKING:-}" ]; then
  # EOL Drupal minor (no secure release): ignore its known advisories, or securitychecker fails on clean code.
  ids=$(composer audit -n --locked --format=json | php -r '
    foreach (json_decode(stream_get_contents(STDIN), true)["advisories"] ?? [] as $list) {
      foreach ($list as $advisory) { echo $advisory["advisoryId"], " "; }
    }') || true
  # shellcheck disable=SC2086
  [ -z "$ids" ] || composer config audit.ignore --json "[\"$(echo $ids | sed 's/ /","/g')\"]"
fi
composer normalize -n
composer show | grep -E '^(drupal/core |drupal/coder|phpstan/phpstan |phpro/grumphp|squizlabs|symfony/console|phpcompatibility)' || true

for file in .editorconfig.dist .twig-cs-fixer.php.dist grumphp.yml.dist mago.toml.dist phpcs.xml.dist phpmd.xml.dist \
  phpstan-drupal-deprecated.neon.dist phpstan.neon.dist qodana.yaml.dist; do
  [ -f "$file" ] && pass "scaffolded $file" || fail "missing scaffolded $file"
done

step "Copy configuration files without .dist (README)"
for file in vendor/johnatas-x/angry-bearded/*.dist vendor/johnatas-x/angry-bearded/.*.dist; do
  cp "$file" "$(basename "$file" .dist)"
done
ls -a

cp -r "$ROOT/tests/fixture/web/." web/
# OOP hooks (#[Hook]) exist since Drupal 11.1.
[ -f web/core/lib/Drupal/Core/Hook/Attribute/Hook.php ] || rm -rf web/modules/custom/ab_test/src/Hook
printf '/vendor/\n/web/core/\n/web/modules/contrib/\n/web/themes/contrib/\n' > .gitignore
git init -q -b JIRA-1-integration-test
git -c user.name=ci -c user.email=ci@example.com commit -qm "JIRA-1 Initial commit" --allow-empty --no-verify
git add -A

step "GrumPHP on clean code"
if vendor/bin/grumphp run --no-interaction --no-ansi; then pass "clean code"; else fail "clean code"; fi

step "GrumPHP without custom theme (README)"
mv web/themes/custom "$WORK/themes-custom"
cp phpcs.xml "$WORK/phpcs.xml"
sed -i '\#<file>web/themes/custom</file>#d' phpcs.xml
git add -A
if vendor/bin/grumphp run --no-interaction --no-ansi; then pass "no custom theme"; else fail "no custom theme"; fi
mv "$WORK/themes-custom" web/themes/custom
cp "$WORK/phpcs.xml" phpcs.xml
git add -A

step "GrumPHP on code with violations"
cp -r "$ROOT/tests/violations/web/." web/
printf '{{ foo|raw  }}\n' >> web/themes/custom/ab_theme/templates/page.html.twig
git add -A
OUTPUT=$(vendor/bin/grumphp run --no-interaction --no-ansi 2>&1) && fail "violations not detected" || true
echo "$OUTPUT"
for task in mago_format mago_lint phpa phpcs phpmd3 phpmnd phpstan twigcs twigcsfixer; do
  if grep -qE "Running task [0-9]+/[0-9]+: $task\.\.\. ✘" <<<"$OUTPUT"; then pass "$task detects violations"; else fail "$task missed violations"; fi
done

step "PHPStan deprecations-only config"
OUTPUT=$(vendor/bin/phpstan analyse -c phpstan-drupal-deprecated.neon --no-progress --error-format=raw 2>&1) || true
echo "$OUTPUT"
if grep -q 'Call to deprecated method hello()' <<<"$OUTPUT" && [ "$(grep -cE '^/.*:[0-9]+:' <<<"$OUTPUT")" -eq 1 ]; then
  pass "only the deprecation is reported"
else
  fail "deprecations-only config"
fi

exit "$FAILED"
