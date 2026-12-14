<?php

/**
 * @file
 * Angry Bearded base PHPStan paths: the custom code directories of the project.
 *
 * Missing directories (e.g. no custom theme) are skipped: PHPStan fails on them.
 */

declare(strict_types=1);

$paths = [];

// Add web/profiles/custom from your phpstan.neon if your project has custom profiles.
foreach (['web/modules/custom', 'web/themes/custom'] as $directory) {
  if (is_dir(getcwd() . '/' . $directory)) {
    $paths[] = getcwd() . '/' . $directory;
  }
}

return ['parameters' => ['paths' => $paths]];
