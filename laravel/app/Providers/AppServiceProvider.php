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
        // Registro de métricas de negócio para o Prometheus (spatie/laravel-prometheus)
        if (class_exists(\Spatie\Prometheus\Facades\Prometheus::class)) {
            \Spatie\Prometheus\Facades\Prometheus::addGauge('pulse_total_leituras')
                ->helpText('Total de medições elétricas salvas no banco de dados')
                ->value(fn () => \App\Models\Dado::count());

            \Spatie\Prometheus\Facades\Prometheus::addGauge('pulse_total_terminais')
                ->helpText('Total de dispositivos terminais cadastrados')
                ->value(fn () => \App\Models\Terminal::count());

            \Spatie\Prometheus\Facades\Prometheus::addGauge('pulse_total_aparelhos')
                ->helpText('Total de aparelhos monitorados')
                ->value(fn () => \App\Models\Aparelho::count());

            \Spatie\Prometheus\Facades\Prometheus::addGauge('pulse_total_usuarios')
                ->helpText('Total de usuários do sistema')
                ->value(fn () => \App\Models\User::count());
        }

        // Inicia o MQTT listener em BACKGROUND
        $process = new Process(['php', base_path('artisan'), 'mqtt:listen']);
        $process->disableOutput();
        $process->start();
    }
}
