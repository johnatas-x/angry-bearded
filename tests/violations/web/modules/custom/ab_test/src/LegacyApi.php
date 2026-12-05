<?php

declare(strict_types=1);

namespace Drupal\ab_test;

/**
 * Exposes a deprecated API, used by the deprecation checks.
 */
final class LegacyApi {

  /**
   * Returns a greeting.
   *
   * @deprecated in ab_test:1.0.0 and is removed from ab_test:2.0.0. Use
   *   \Drupal\ab_test\LegacyApi::greeting() instead.
   *
   * @see https://www.drupal.org/node/1
   */
  public static function hello(): string {
    return self::greeting();
  }

  /**
   * Returns a greeting.
   */
  public static function greeting(): string {
    return 'Hello';
  }

}
