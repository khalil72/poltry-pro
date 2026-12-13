<?php
namespace App\Core;

class ValidationException extends \RuntimeException
{
    public function __construct(public array $errors)
    {
        parent::__construct(__('The form has errors.'));
    }
}
