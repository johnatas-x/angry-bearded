<?php

declare(strict_types=1);

namespace Drupal\ab_test\Command;

use Drupal\ab_test\Exception\AbTestException;
use Symfony\Component\Console\Attribute\AsCommand;
use Symfony\Component\Console\Command\Command;
use Symfony\Component\Console\Input\InputArgument;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;

/**
 * Greets someone.
 */
#[AsCommand(name: 'ab-test:hello', description: 'Greets someone.')]
final class HelloCommand extends Command {

  /**
   * {@inheritdoc}
   */
  protected function configure(): void {
    $this->addArgument('name', InputArgument::REQUIRED, 'The name to greet.');
  }

  /**
   * {@inheritdoc}
   */
  public function execute(InputInterface $input, OutputInterface $output): int {
    $name = $input->getArgument('name');

    if (!is_string($name) || $name === '') {
      throw new AbTestException('The name must be a non-empty string.');
    }

    $output->writeln('Hello ' . $name . '!');

    return self::SUCCESS;
  }

}
