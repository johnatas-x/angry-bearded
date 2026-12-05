<?php

/**
 * @file
 * Twig CS Fixer configuration: lint custom Drupal extensions only.
 */

declare(strict_types=1);

use TwigCsFixer\Config\Config;
use TwigCsFixer\File\Finder;

$finder = (new Finder())->append([]);

foreach (['web/modules/custom', 'web/profiles/custom', 'web/themes/custom'] as $directory) {
  if (is_dir(__DIR__ . '/' . $directory)) {
    $finder->in(__DIR__ . '/' . $directory);
  }
}

return (new Config())->setFinder($finder);
