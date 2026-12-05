<?php

declare(strict_types=1);

namespace Drupal\ab_test\Hook;

use Drupal\Core\Hook\Attribute\Hook;

/**
 * Hook implementations for AB Test.
 */
final class AbTestHooks {

  /**
   * Implements hook_page_attachments().
   */
  #[Hook('page_attachments')]
  public function pageAttachments(array &$attachments): void {
    $attachments['#cache']['tags'][] = 'ab_test';
  }

}
