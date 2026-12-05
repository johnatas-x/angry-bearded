<?php

declare(strict_types=1);

namespace Drupal\ab_test\Controller;

use Drupal\Core\Controller\ControllerBase;

/**
 * Returns responses for AB Test routes.
 */
final class HelloController extends ControllerBase {

  /**
   * Builds the response.
   *
   * @return array<string, mixed>
   *   A render array.
   */
  public function content(): array {
    return [
      '#theme' => 'ab_test_hello',
      '#name' => $this->currentUser()->getDisplayName(),
    ];
  }

}
