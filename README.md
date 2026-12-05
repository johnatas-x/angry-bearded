# 🐦 Angry Bearded

<img src="https://raw.githubusercontent.com/johnatas-x/angry-bearded/main/resources/angry-bearderd.png" align="left" width="128" alt="Angry Bearded logo"/>

[![CI](https://github.com/johnatas-x/angry-bearded/actions/workflows/ci.yml/badge.svg)](https://github.com/johnatas-x/angry-bearded/actions/workflows/ci.yml)
[![Packagist](https://img.shields.io/packagist/v/johnatas-x/angry-bearded)](https://packagist.org/packages/johnatas-x/angry-bearded)
[![License](https://img.shields.io/packagist/l/johnatas-x/angry-bearded)](LICENSE)

A pre-configured [GrumPHP](https://github.com/phpro/grumphp) for Drupal projects: one `composer require` brings
PHPStan (level 10), PHP_CodeSniffer (Drupal + Slevomat), PHPMD, Mago, Twig linters and more, wired to your Git hooks.

The rules are intentionally strict: copy the configuration files into your project and make them yours.

<br clear="left"/>

## 📦 Which version?

| Version | Drupal       | PHP        | Branch | Tested in CI with                     |
|---------|--------------|------------|--------|---------------------------------------|
| `^4`    | 12           | 8.5+ [¹]   | `main` | Drupal 12.0 on PHP 8.5 and 8.6        |
| `^3`    | 11.3+        | 8.4, 8.5   | `3.x`  | Drupal 11.3 / PHP 8.4, 11.4 / PHP 8.5 |
| `^2`    | 10.5+, 11    | 8.3+       | `2.x`  | Drupal 10.6, 11.3 / PHP 8.3, 11.4 / PHP 8.4 |
| `^1`    | 10.5+        | 8.1, 8.2   | `1.x`  | Drupal 10.6 on PHP 8.1 and 8.2        |

All four branches are maintained: dependencies are updated automatically and each combination above is installed and
checked against a real Drupal project on every change (see [Maintenance](#-maintenance)).

[¹]: PHP 8.6 is experimental, see [Known issues](#-known-issues).

## 🔧 Included tools

| GrumPHP task                            | Tool                                                                                                                                         | Default        |
|-----------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------|----------------|
| `phpstan`                               | [PHPStan](https://phpstan.org/) level 10, [phpstan-drupal](https://github.com/mglaman/phpstan-drupal), strict, deprecation and banned code rules, [dead code detector](https://github.com/shipmonk-rnd/dead-code-detector) | ✅              |
| `phpcs`                                 | [PHP_CodeSniffer](https://github.com/PHPCSStandards/PHP_CodeSniffer), [Drupal Coder](https://www.drupal.org/project/coder), [Slevomat](https://github.com/slevomat/coding-standard), [PHPCompatibility](https://github.com/PHPCompatibility/PHPCompatibility) | ✅              |
| `phpmd3` (`phpmd` in 1.x)               | [PHPMD](https://phpmd.org/)                                                                                                                  | ✅              |
| `mago_format`, `mago_lint`              | [Mago](https://github.com/carthage-software/mago), with [Mago for Drupal](https://www.drupal.org/project/mago) in 4.x. Lint is non-blocking. Not in 1.x. | ✅              |
| `mago_analyze`, `mago_guard`            | Mago                                                                                                                                         | ❌              |
| `phpcpd`                                | [PHP Copy/Paste Detector](https://github.com/johnatas-x/phpcpd)                                                                              | ✅              |
| `phpmnd`                                | [PHP Magic Number Detector](https://github.com/povils/phpmnd)                                                                                | ✅              |
| `phpa`                                  | [PHP Assumptions](https://github.com/rskuipers/php-assumptions) (via [grumphp-phpa](https://github.com/johnatas-x/grumphp-phpa))             | ✅              |
| `phplint`                               | [PHP Parallel Lint](https://github.com/php-parallel-lint/PHP-Parallel-Lint)                                                                  | ✅              |
| `twigcs`, `twigcsfixer`                 | [Twigcs](https://github.com/friendsoftwig/twigcs), [Twig CS Fixer](https://github.com/VincentLanglet/Twig-CS-Fixer)                         | ✅              |
| `composer`, `composer_normalize`        | `composer validate`, [composer-normalize](https://github.com/ergebnis/composer-normalize)                                                   | ✅              |
| `securitychecker_composeraudit`         | `composer audit`                                                                                                                             | ✅              |
| `phpversion`                            | Fails when the running PHP version is older than the project's or end of life (warns only in 1.x)                                          | ✅              |
| `jsonlint`, `yamllint`, `xmllint`       | GrumPHP linters                                                                                                                              | ✅              |
| `git_branch_name`, `git_commit_message` | Branch and commit message conventions: `JIRA-123` example, [adapt it](#commit-message-and-branch-name)                                      | ❌              |
| `composer_require_checker`              | [ComposerRequireChecker](https://github.com/maglnet/ComposerRequireChecker): needs an `autoload` section in your `composer.json`           | ❌              |
| `phpdd`                                 | [PhpDeprecationDetector](https://github.com/johnatas-x/grumphp-phpdd): deprecated (only knows PHP ≤ 8.1, PHPCompatibility covers it), removed in 4.0 | ❌              |
| `git_blacklist`, `phpunit`              | GrumPHP                                                                                                                                      | ❌              |

## 🚀 Installation

### Requirements

- A Composer-based Drupal project: `web/` docroot, custom code in `web/modules/custom` and `web/themes/custom`.
- PHP extension `bcmath` (included in DDEV and Docksal images).

### 1. Require the package

Some tools have no stable release yet: your project must accept these pre-releases explicitly
(not needed if your `minimum-stability` is already `dev`). `-W` lets Composer adjust shared dependencies.

```bash
# Drupal 12
composer require --dev -W johnatas-x/angry-bearded:^4 "phpcompatibility/php-compatibility:*@alpha" "drupal/mago:*@beta"

# Drupal 11.3+
composer require --dev -W johnatas-x/angry-bearded:^3 phpcompatibility/php-compatibility:dev-develop

# Drupal 10.5+ / 11 (PHP 8.3+), and Drupal 10.5+ (PHP 8.1+)
composer require --dev -W johnatas-x/angry-bearded:^2 "phpcompatibility/php-compatibility:*@alpha"
composer require --dev -W johnatas-x/angry-bearded:^1 "phpcompatibility/php-compatibility:*@alpha"
```

If GrumPHP asks to create a `grumphp.yml` file, answer **no**.

### 2. Copy the configuration files

The package ships `*.dist` files. Copy them to your project root **without** the `.dist` extension, then commit them:
they are now your project's configuration.

```bash
for file in vendor/johnatas-x/angry-bearded/*.dist vendor/johnatas-x/angry-bearded/.*.dist; do
  cp "$file" "$(basename "$file" .dist)"
done
```

| File                             | Tool                                                                 |
|----------------------------------|----------------------------------------------------------------------|
| `grumphp.yml`                    | GrumPHP tasks                                                        |
| `phpstan.neon`                   | PHPStan                                                              |
| `phpstan-drupal.neon`            | Drupal-specific PHPStan exceptions, included by `phpstan.neon`       |
| `phpstan-drupal-deprecated.neon` | Soft alternative: Drupal and Symfony deprecations only               |
| `phpcs.xml`                      | PHP_CodeSniffer                                                      |
| `phpmd.xml`                      | PHPMD                                                                |
| `mago.toml`                      | Mago (2.x and up)                                                    |
| `.twig-cs-fixer.php`             | Twig CS Fixer                                                        |
| `.editorconfig`                  | Editors                                                              |
| `qodana.yaml`                    | [Qodana](https://www.jetbrains.com/qodana/) template                 |

Delete the files you don't need (e.g. `qodana.yaml`, or `phpstan-drupal-deprecated.neon`).

### Optional: keep the `.dist` references up to date

With [`drupal/core-composer-scaffold`](https://github.com/drupal/core-composer-scaffold) (present in projects created
from `drupal/recommended-project`), allow this package to copy the `.dist` files to your project root on each Composer
operation. Your own copies are never touched, and you can compare them with the latest `.dist` after an upgrade.

```json
{
  "extra": {
    "drupal-scaffold": {
      "allowed-packages": ["johnatas-x/angry-bearded"]
    }
  }
}
```

Add `/*.dist` and `/.*.dist` to your `.gitignore`.
To skip some files, see ["Excluding scaffold files"](https://github.com/drupal/core-composer-scaffold#excluding-scaffold-files).

## 🚧 Usage

Git hooks are installed by GrumPHP on `composer install`. If they don't trigger, run `vendor/bin/grumphp git:init`.

```bash
vendor/bin/grumphp run              # Check the whole project.
vendor/bin/grumphp run --tasks=phpstan,phpcs
vendor/bin/mago lint                # Details of mago_lint issues (GrumPHP only shows a summary).
```

See [GrumPHP's documentation](https://github.com/phpro/grumphp/blob/master/doc/commands.md) for more commands.

## 💈 Customising

Everything happens in your copies. Common adjustments:

### Local environment

Hooks run GrumPHP inside your container through `grumphp.git_hook_variables.EXEC_GRUMPHP_COMMAND`:

| Environment          | Value                          |
|----------------------|--------------------------------|
| DDEV (default)       | `ddev exec php`                |
| Docksal              | `fin exec`                     |
| PHP on your machine  | `exec`                         |

Run `vendor/bin/grumphp git:init` after changing it. If your `composer.json` sets `config.bin-dir`, update
`parameters.bin_dir` too.

### Commit message and branch name

`git_commit_message` and `git_branch_name` are disabled examples requiring a `JIRA-123` issue key and forbidding commits on
`master` / `develop`. Set your own patterns, then enable them:

```yaml
# grumphp.yml
grumphp:
  tasks:
    git_commit_message:
      matchers:
        Must contain issue number: /PROJ-\d+/
      metadata:
        enabled: true
    git_branch_name:
      whitelist:
        - '/^(feature|bugfix|hotfix)\/PROJ-\d+/'
      metadata:
        enabled: true
```

### Run some tasks only locally, or only in CI

Toggle tasks with environment variables, defaulting to `false`:

```yaml
# grumphp.yml
parameters:
  env(IS_DDEV_PROJECT): 'false'
  env(IS_MR_PIPELINE): 'false'
grumphp:
  fixer:
    enabled: '%env(bool:IS_DDEV_PROJECT)%'
  tasks:
    phpunit:
      metadata:
        enabled: '%env(bool:IS_MR_PIPELINE)%'
```

### Paths

Custom code paths default to `web/modules/custom` and `web/themes/custom`. Tests directories are excluded.
If you have custom install profiles, add `web/profiles/custom` to `phpstan.neon`, `phpcs.xml`, `mago.toml` and `.twig-cs-fixer.php`.

### Deprecations only (soft mode)

For legacy projects, point the `phpstan` task to the soft configuration, which only reports Drupal and Symfony deprecations:

```yaml
# grumphp.yml
grumphp:
  tasks:
    phpstan:
      configuration: phpstan-drupal-deprecated.neon
```

### Mago

In 4.x, `mago.toml` extends the [Mago for Drupal](https://www.drupal.org/project/mago) preset, which brings Drupal coding
standards rules (aiming for parity with Coder) and analyzer plugins aware of Drupal services, entities and plugins.
In 2.x and 3.x, `mago.toml` follows the same settings without the extension; to use it,
`composer require --dev "drupal/mago:*@beta"` and add `extends = "vendor/drupal/mago/drupal.mago.toml"` to `mago.toml`.

### Commit banners

The Drupal logo celebrates successful runs, the grumpy one scolds failures (`resources/happy.txt` is also available).
Use your own file, or disable them:

```yaml
# grumphp.yml
grumphp:
  ascii:
    succeeded: .ddev/files/my-banner.txt
    failed: ~
```

### ComposerRequireChecker

Disabled by default: it only works if your root `composer.json` declares an `autoload` section covering your custom code.

## 🧪 PHPUnit

PHPUnit and `drupal/core-dev` are not bundled: their versions depend on your Drupal core.

1. Require `drupal/core-dev` (same version as your Drupal core) as a dev dependency.
   **3.x only**: `drupal/core-dev` 11 requires Coder 8 while 3.x ships Coder 9 (for PHP_CodeSniffer 4). Alias it first
   (Coder 9 is backward compatible):
   ```json
   "require-dev": {
       "drupal/coder": "9.0.1 as 8.3.31"
   }
   ```
2. Add your `phpunit.xml` at the project root.
3. Enable (and configure) the `phpunit` task in your `grumphp.yml`.

## ⬆️ Upgrading

Your copies are never overwritten: compare them with `vendor/johnatas-x/angry-bearded/*.dist` and pick the changes you want.

Notable changes in 1.8 / 2.9 / 3.15 / 4.0:

- `phpcs`: `standard: [ ]` (PHP_CodeSniffer finds `phpcs.xml` itself).
- `phpa`: `path: web/modules/custom` (it crashed on missing directories).
- `twigcsfixer`: `paths: [ ]`, paths now live in `.twig-cs-fixer.php`.
- `git_branch_name`, `git_commit_message`, `composer_require_checker`, `phpdd`: disabled. Remove the `phpdd` task and the
  `GrumphpPhpdd\ExtensionLoader` extension before upgrading to 4.0.
- `process_timeout: 360`. `web/profiles/custom` removed from paths. Tests excluded from PHPStan.
- `phpcs.xml`: lowercase `{@inheritdoc}` enforced, OOP hooks (`*/Hook/*Hooks.php`) allowed untyped parameters,
  `ClassCanBeReadonly` excluded. `phpmd.xml`: CyclomaticComplexity 11, CouplingBetweenObjects 16.
- `mago.toml`: aligned with the Mago for Drupal preset (4.x extends it).

Coming from **1.x ≤ 1.7 or 2.x ≤ 2.1** (PHPStan 1 era), also:

- `drupal-check` is replaced by PHPStan + phpstan-drupal: remove `GrumphpDrupalCheck\ExtensionLoader` and the `drupal_check` task from `grumphp.yml`.
- PHPStan 2: remove `checkMissingIterableValueType` and `checkGenericClassInNonGenericObjectType` from `phpstan.neon`
  (see the [PHPStan 2 upgrade guide](https://github.com/phpstan/phpstan/blob/2.1.x/UPGRADING.md)).
- `phpcs.xml`: `SlevomatCodingStandard.Files.FunctionLength` is now `SlevomatCodingStandard.Functions.FunctionLength`.
- Expect new findings from up-to-date Coder and Slevomat rules; most are fixed by `vendor/bin/phpcbf`.

## ⚠️ Known issues

- **PHP 8.6 + PHPMD**: PHPMD's parallel workers crash on a deprecation raised by PDepend
  ([pdepend/pdepend#996](https://github.com/pdepend/pdepend/issues/996), [phpmd/phpmd#1370](https://github.com/phpmd/phpmd/issues/1370)).
  Until fixed upstream, disable the `phpmd3` task or hide deprecations (`error_reporting = E_ALL & ~E_DEPRECATED`).
- **Drupal 11 + PHP 8.6**: not supported by 3.x, ComposerRequireChecker's last Symfony 7 release doesn't support PHP 8.6.
- **Drupal 12 + Drush**: no stable Drush release supports Drupal 12 yet.
- **PHP 8.1** is end of life: 1.x keeps working, but `phpversion` warns and `roave/security-advisories` refuses PHP 8.1.

## 🛠 Maintenance

- One branch per major: `main` (4.x), `3.x`, `2.x`, `1.x`. Fix the oldest affected branch first, then port upward.
- Dependencies are pinned and updated by [Renovate](renovate.json) on all branches, automerged when CI passes.
  Per-branch caps keep each branch compatible with its Drupal / PHP versions.
- CI ([`ci.yml`](.github/workflows/ci.yml)) installs the package in a real Drupal project for each supported combination,
  copies the configuration files as documented above, then checks that GrumPHP passes on [clean code](tests/fixture)
  and catches [known violations](tests/violations).
- Run the same test locally with Docker (`tests/docker.sh <php> <drupal constraint>`), e.g. on `main`:
  ```bash
  EXTRA_REQS='phpcompatibility/php-compatibility:*@alpha drupal/mago:*@beta' tests/docker.sh 8.5 '^12@rc'
  ```
