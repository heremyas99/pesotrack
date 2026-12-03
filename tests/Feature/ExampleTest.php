<?php

namespace Tests\Feature;

use Tests\TestCase;

class ExampleTest extends TestCase
{
    public function test_the_home_page_serves_the_tracker_view(): void
    {
        $this->withoutVite()
            ->get('/')
            ->assertOk()
            ->assertViewIs('app');
    }
}
