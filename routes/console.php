<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// Used on the hosted server: seed demo data only when the database is empty.
Artisan::command('app:seed-if-empty', function () {
    if (\App\Models\Category::query()->exists()) {
        $this->info('Database already has data; skipping seed.');
        return;
    }
    $this->call('db:seed', ['--force' => true]);
})->purpose('Seed the demo data on first deploy');
