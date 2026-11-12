<?php

use App\Models\Aparelho;
use App\Models\Dado;
use App\Models\Terminal;
use App\Models\User;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

// Endpoint /prometheus: Rota nativa compatível com o formato Prometheus e spatie/laravel-prometheus
Route::get('/prometheus', function () {
    $dadosCount = Dado::count();
    $terminaisCount = Terminal::count();
    $aparelhosCount = Aparelho::count();
    $usersCount = User::count();

    $output = [
        '# HELP pulse_total_leituras Total de medicoes eletricas salvas no banco de dados',
        '# TYPE pulse_total_leituras gauge',
        "pulse_total_leituras {$dadosCount}",
        '# HELP pulse_total_terminais Total de dispositivos terminais cadastrados',
        '# TYPE pulse_total_terminais gauge',
        "pulse_total_terminais {$terminaisCount}",
        '# HELP pulse_total_aparelhos Total de aparelhos monitorados',
        '# TYPE pulse_total_aparelhos gauge',
        "pulse_total_aparelhos {$aparelhosCount}",
        '# HELP pulse_total_usuarios Total de usuarios do sistema',
        '# TYPE pulse_total_usuarios gauge',
        "pulse_total_usuarios {$usersCount}",
    ];

    return response(implode("\n", $output) . "\n", 200, [
        'Content-Type' => 'text/plain; version=0.0.4; charset=utf-8',
    ]);
});

