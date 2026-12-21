<?php

namespace Tests;

use Illuminate\Foundation\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    /**
     * Reference data (categories, sizes, fees...) is seeded once when the test database is
     * migrated; each test then runs inside a transaction on top of it.
     */
    protected bool $seed = true;
}
