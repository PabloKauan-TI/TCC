<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use Symfony\Component\Process\Process;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        // Inicia o MQTT listener em BACKGROUND
        $process = new Process(['php', base_path('artisan'), 'mqtt:listen']);
        $process->disableOutput();
        $process->start();
    }
}
