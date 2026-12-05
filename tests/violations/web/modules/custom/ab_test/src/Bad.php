<?php

namespace Drupal\ab_test;

class Bad {
  public function x($a) {
    var_dump($a);
    if ($a == 42) { return \Drupal::service('foo')->bar(); }
    return array_filter([$a]);
  }
}
