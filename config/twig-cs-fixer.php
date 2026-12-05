<?php

/**
 * @file
 * Angry Bearded base Twig CS Fixer configuration: lints custom Drupal extensions only.
 */

declare(strict_types=1);

use TwigCsFixer\Config\Config;
use TwigCsFixer\File\Finder;

$finder = (new Finder())->append([]);

foreach (['web/modules/custom', 'web/themes/custom'] as $directory) {
  if (is_dir(getcwd() . '/' . $directory)) {
    $finder->in(getcwd() . '/' . $directory);
  }
}

return (new Config())->setFinder($finder);
