# 🐦 Angry Bearded

<img src="https://raw.githubusercontent.com/johnatas-x/angry-bearded/main/resources/angry-bearderd.png" align="left" width="128" alt="Angry Bearded logo"/>

[![CI](https://github.com/johnatas-x/angry-bearded/actions/workflows/ci.yml/badge.svg)](https://github.com/johnatas-x/angry-bearded/actions/workflows/ci.yml)
[![Packagist](https://img.shields.io/packagist/v/johnatas-x/angry-bearded)](https://packagist.org/packages/johnatas-x/angry-bearded)

A pre-configured [GrumPHP](https://github.com/phpro/grumphp) for Drupal projects: one `composer require` gives you
PHPStan (level 10), PHP_CodeSniffer (Drupal + Slevomat), PHPMD, Mago, Twig linters and more, wired to your Git hooks.

The rules are intentionally strict. Every config file is a `.dist` you can override.

<br clear="left"/>

## 📦 Which version?

| Version | Drupal          | PHP          | Status                            | Branch |
|---------|-----------------|--------------|-----------------------------------|--------|
| `4.x`   | 12              | 8.5, 8.6 [¹] | ✅ Active                          | `main` |
| `3.x`   | 11.3+           | 8.4, 8.5     | 🔧 Maintained (dependency updates) | `3.x`  |
| `2.x`   | 10, 11          | 8.3, 8.4     | ⛔ Unmaintained [²]                | —      |
| `1.7.*` | 10              | 8.2          | ⛔ Unmaintained [²]                | —      |
| `1.6.*` | 10              | 8.1          | ⛔ Unmaintained [²]                | —      |

Each supported combination is tested in CI against a real Drupal project (see [Maintenance](#-maintenance)).

[¹]: PHP 8.6 is experimental, see [Known issues](#-known-issues).

[²]: No longer installable on current Drupal 10.5+ / 11.3+ releases (dependency conflicts). Existing projects keep working with their lock file.

## 🔧 Included tools

| GrumPHP task                    | Tool                                                                                                                                                                               | Enabled  |
|---------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------|
| `phpstan`                       | [PHPStan](https://phpstan.org/) level 10 + [phpstan-drupal](https://github.com/mglaman/phpstan-drupal), strict rules, deprecation rules, banned code, [dead code detector](https://github.com/shipmonk-rnd/dead-code-detector) | ✅        |
| `phpcs`                         | [PHP_CodeSniffer](https://github.com/PHPCSStandards/PHP_CodeSniffer) with [Drupal Coder](https://www.drupal.org/project/coder), [Slevomat](https://github.com/slevomat/coding-standard), [PHPCompatibility](https://github.com/PHPCompatibility/PHPCompatibility) | ✅        |
| `phpmd3`                        | [PHPMD](https://phpmd.org/)                                                                                                                                                        | ✅        |
| `mago_format`, `mago_lint`      | [Mago](https://github.com/carthage-software/mago) (lint is non-blocking)                                                                                                           | ✅        |
| `mago_analyze`, `mago_guard`    | Mago                                                                                                                                                                               | ❌        |
| `phpcpd`                        | [PHP Copy/Paste Detector](https://github.com/johnatas-x/phpcpd)                                                                                                                    | ✅        |
| `phpmnd`                        | [PHP Magic Number Detector](https://github.com/povils/phpmnd)                                                                                                                      | ✅        |
| `phpa`                          | [PHP Assumptions](https://github.com/rskuipers/php-assumptions) (via [grumphp-phpa](https://github.com/johnatas-x/grumphp-phpa))                                                   | ✅        |
| `phpdd`                         | [PhpDeprecationDetector](https://github.com/johnatas-x/php-deprecation-detector) (via [grumphp-phpdd](https://github.com/johnatas-x/grumphp-phpdd))                               | ✅        |
| `phplint`                       | [PHP Parallel Lint](https://github.com/php-parallel-lint/PHP-Parallel-Lint)                                                                                                        | ✅        |
| `twigcs`, `twigcsfixer`         | [Twigcs](https://github.com/friendsoftwig/twigcs), [Twig CS Fixer](https://github.com/VincentLanglet/Twig-CS-Fixer)                                                               | ✅        |
| `composer`, `composer_normalize` | `composer validate`, [composer-normalize](https://github.com/ergebnis/composer-normalize)                                                                                         | ✅        |
| `securitychecker_composeraudit` | `composer audit`                                                                                                                                                                   | ✅        |
| `jsonlint`, `yamllint`, `xmllint` | GrumPHP linters                                                                                                                                                                  | ✅        |
| `phpversion`                    | Checks the running PHP version                                                                                                                                                     | ✅        |
| `git_branch_name`, `git_commit_message` | Branch / commit message conventions (`JIRA-123`, see [Customising](#-customising))                                                                                         | ✅        |
| `composer_require_checker`      | [ComposerRequireChecker](https://github.com/maglnet/ComposerRequireChecker) — needs an `autoload` section in your `composer.json` | ❌        |
| `git_blacklist`, `phpunit`      | GrumPHP                                                                                                                                                                            | ❌        |

## 🚀 Installation

### Requirements

- A Composer-based Drupal project with the standard layout (`web/` docroot, custom code in `web/modules/custom` and `web/themes/custom`).
- PHP extension `bcmath` (required by ComposerRequireChecker's dependencies; included in DDEV).

### 1. Allow scaffolding (recommended)

This package uses [`drupal/core-composer-scaffold`](https://github.com/drupal/core-composer-scaffold), already present in projects created from `drupal/recommended-project`.
Allow it to copy the configuration files to your project root:

```json
{
  "extra": {
    "drupal-scaffold": {
      "allowed-packages": [
        "johnatas-x/angry-bearded"
      ]
    }
  }
}
```

### 2. Require the package

PHPCompatibility has no stable release supporting PHP_CodeSniffer 4 yet, so your project must explicitly accept its pre-release.
Require both at once:

```bash
# Drupal 12
composer require --dev johnatas-x/angry-bearded:^4 "phpcompatibility/php-compatibility:*@alpha"

# Drupal 11.3+
composer require --dev johnatas-x/angry-bearded:^3 phpcompatibility/php-compatibility:dev-develop
```

If GrumPHP asks to create a `grumphp.yml` file, answer **no**: the scaffolded `grumphp.yml.dist` is used.

### 3. Scaffolded files

| File                                  | Updated on each Composer operation | Purpose                                                    |
|---------------------------------------|------------------------------------|------------------------------------------------------------|
| `grumphp.yml.dist`                    | ❌ (created once)                   | GrumPHP tasks                                              |
| `mago.toml`                           | ❌ (created once)                   | Mago (does not read `.dist` files)                         |
| `phpstan.neon.dist`                   | ✅                                  | PHPStan                                                    |
| `phpstan-drupal.neon.dist`            | ✅                                  | Drupal-specific PHPStan exceptions (included by the above) |
| `phpstan-drupal-deprecated.neon.dist` | ✅                                  | Soft alternative: Drupal/Symfony deprecations only         |
| `phpcs.xml.dist`                      | ✅                                  | PHP_CodeSniffer                                            |
| `phpmd.xml.dist`                      | ✅                                  | PHPMD                                                      |
| `.twig-cs-fixer.dist.php`             | ✅                                  | Twig CS Fixer                                              |
| `.editorconfig.dist`                  | ✅                                  | Editor settings (rename to `.editorconfig` to use it)      |
| `qodana.yaml.dist`                    | ✅                                  | [Qodana](https://www.jetbrains.com/qodana/) template       |

To stop a file from being updated, exclude it from scaffolding (see ["Excluding scaffold files"](https://github.com/drupal/core-composer-scaffold#excluding-scaffold-files)):

```json
{
  "extra": {
    "drupal-scaffold": {
      "file-mapping": {
        "[project-root]/phpmd.xml.dist": false
      }
    }
  }
}
```

### Without drupal/core-composer-scaffold

Copy the files yourself after `composer require`:

```bash
cp vendor/johnatas-x/angry-bearded/{*.dist,.editorconfig.dist,.twig-cs-fixer.dist.php} .
mv mago.toml.dist mago.toml
```

## 🚧 Usage

Git hooks are installed by GrumPHP on `composer install`. If they don't trigger, run `vendor/bin/grumphp git:init`.

Check the whole project at any time:

```bash
vendor/bin/grumphp run
```

> [!IMPORTANT]
> Hooks run GrumPHP through **DDEV** (`EXEC_GRUMPHP_COMMAND: ddev exec php` in `grumphp.yml.dist`).
> Without DDEV, replace it with `php` or your own container command.

See [GrumPHP's documentation](https://github.com/phpro/grumphp/blob/master/doc/commands.md) for more commands.

## 💈 Customising

Override any `.dist` file by creating the non-dist version next to it (`grumphp.yml`, `phpstan.neon`, `phpcs.xml`,
`.twig-cs-fixer.php`…): tools pick it first, and scaffolding never touches it.
PHPMD is the exception: point the `phpmd3.ruleset` option of `grumphp.yml` to your file.

### Commit message and branch name

The defaults require a `JIRA-123` issue key in commit messages and branch names, and forbid committing on `master` or `develop`.
Adapt the [`git_commit_message`](https://github.com/phpro/grumphp/blob/master/doc/tasks/git_commit_message.md) and
[`git_branch_name`](https://github.com/phpro/grumphp/blob/master/doc/tasks/git_branch_name.md) tasks, e.g. for YouTrack:

```yaml
# grumphp.yml
grumphp:
  tasks:
    git_commit_message:
      matchers:
        Must contain issue number: /YouTrack #\d+/
```

### Custom install profiles

Custom code paths default to `web/modules/custom` and `web/themes/custom`.
If you have custom profiles, add `web/profiles/custom` to `phpstan.neon`, `phpcs.xml` and `mago.toml`.

### Deprecations only (soft mode)

For legacy projects, use `phpstan-drupal-deprecated.neon.dist` instead of `phpstan.neon.dist`: it only reports Drupal and Symfony deprecations.

```yaml
# grumphp.yml
grumphp:
  tasks:
    phpstan:
      configuration: phpstan-drupal-deprecated.neon.dist
```

### Commit banners

The Drupal logo celebrates successful runs, the grumpy one scolds failures (`resources/happy.txt` is also available).
Disable them all, or one of them:

```yaml
# grumphp.yml
grumphp:
  ascii: ~
  # or
  ascii:
    succeeded: ~
```

### ComposerRequireChecker

Disabled by default: it only works if your root `composer.json` declares an `autoload` section covering your custom code.
Enable it with `composer_require_checker.metadata.enabled: true`.

## 🧪 PHPUnit

PHPUnit and `drupal/core-dev` are not bundled: their versions depend on your Drupal core. To add them:

1. Require `drupal/core-dev` (same version as your Drupal core) as a dev dependency.
   **3.x only**: `drupal/core-dev` 11 requires Coder 8 while this package ships Coder 9 (for PHP_CodeSniffer 4).
   Alias it first (Coder 9 is backward compatible):
   ```json
   "require-dev": {
       "drupal/coder": "9.0.1 as 8.3.31"
   }
   ```
2. Add your `phpunit.xml` at the project root.
3. Enable (and configure) the `phpunit` task in your `grumphp.yml`.

## ⬆️ Upgrading

`grumphp.yml.dist` and `mago.toml` are never overwritten. When upgrading from an older release, compare them with
`vendor/johnatas-x/angry-bearded/` and apply the changes you want. Since 3.15 / 4.0:

- `phpcs`: `standard: [ ]` (auto-discovers `phpcs.xml` then `phpcs.xml.dist`).
- `phpmd3`: `ruleset: [ phpmd.xml.dist ]`.
- `phpa`: `path: web/modules/custom` (missing directories made it crash).
- `twigcsfixer`: `paths: [ ]` (paths now live in `.twig-cs-fixer.dist.php`).
- `composer_require_checker`: disabled by default.
- `process_timeout`: 300.
- Mago now reads `mago.toml` (it never read `mago.toml.dist`): it may report new issues. You can delete `mago.toml.dist`.
- **4.0**: `phpversion.project: '8.5'`, `mago.toml` `php-version = "8.5.0"`.

## ⚠️ Known issues

- **PHP 8.6 + PHPMD**: PHPMD's parallel workers crash on a deprecation raised by PDepend
  ([pdepend/pdepend#996](https://github.com/pdepend/pdepend/issues/996), [phpmd/phpmd#1370](https://github.com/phpmd/phpmd/issues/1370)).
  Until fixed upstream, disable the `phpmd3` task or hide deprecations (`error_reporting = E_ALL & ~E_DEPRECATED`).
- **phpdd** only knows PHP versions up to 8.1; PHPCompatibility covers newer ones.
- **Drupal 12 + Drush**: no stable Drush release supports Drupal 12 yet.

## 🛠 Maintenance

- `main` holds the latest major (4.x), `3.x` the previous one. Fixes go to `3.x` first, then are merged into `main`.
- Dependencies are pinned and updated by [Renovate](renovate.json) on both branches. Updates are automerged when CI passes.
- CI ([`ci.yml`](.github/workflows/ci.yml)) installs the package in a real Drupal project for each supported Drupal/PHP
  combination, then checks that GrumPHP passes on [clean code](tests/fixture) and catches [known violations](tests/violations).
- Run the same test locally with Docker:
  ```bash
  # tests/docker.sh <php> <drupal constraint>
  EXTRA_REQS='phpcompatibility/php-compatibility:*@alpha' tests/docker.sh 8.5 '^12@rc'
  DRUSH='^13' EXTRA_REQS='phpcompatibility/php-compatibility:dev-develop' tests/docker.sh 8.4 '~11.3.0'
  ```
