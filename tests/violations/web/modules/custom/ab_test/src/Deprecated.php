<?php

declare(strict_types=1);

namespace Drupal\ab_test;

/**
 * Calls a deprecated API.
 */
final class Deprecated {

  /**
   * Builds a greeting.
   */
  public function build(): string {
    return LegacyApi::hello();
  }

}
