<?php

namespace Database\Seeders;

use App\Models\Dado;
use App\Models\Terminal;
use Carbon\Carbon;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class DadoSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Desativa checagem de FK temporariamente para limpeza rápida
        DB::statement('SET FOREIGN_KEY_CHECKS=0;');
        Dado::truncate();
        DB::statement('SET FOREIGN_KEY_CHECKS=1;');

        $terminais = Terminal::with('aparelho')->get();
        if ($terminais->isEmpty()) {
            return;
        }

        $now = Carbon::now();
        $batch = [];
        $batchSize = 500;

        foreach ($terminais as $terminal) {
            $aparelho = $terminal->aparelho;
            $maxPower = $aparelho ? (float) $aparelho->power : 3000.0;
            $nominalVoltage = $aparelho ? (float) $aparelho->voltage : 220.0;

            // Linha de base cumulativa realista em kWh (proporcional ao porte do aparelho)
            $accumulatedEnergy = ($maxPower / 1000.0) * rand(800, 1600);

            // Inicia geração há 5 meses a partir do dia 1 do mês
            $currentDate = $now->copy()->subMonths(5)->startOfMonth();

            while ($currentDate->lessThanOrEqualTo($now)) {
                // Estratégia de resolução temporal:
                // - Últimas 48 horas: leituras a cada 15 minutos (alta resolução para gráficos do terminal)
                // - Restante do mês atual: a cada 2 horas (para curvas diárias do dashboard)
                // - Meses anteriores: a cada 4 horas (para histórico semestral de faturas)
                $hoursFromNow = $currentDate->diffInHours($now, false);

                if ($hoursFromNow <= 48) {
                    $stepMinutes = 15;
                } elseif ($currentDate->isSameMonth($now)) {
                    $stepMinutes = 120; // 2 horas
                } else {
                    $stepMinutes = 240; // 4 horas
                }

                $deltaHours = $stepMinutes / 60.0;
                $hour = $currentDate->hour;
                $isWeekend = $currentDate->isWeekend();

                // 1. Potência Ativa (W) com curva comportamental realista
                $power = $this->calculatePower($terminal->name, $maxPower, $hour, $isWeekend);

                // 2. Tensão (V) com pequenas variações nominais (216V a 224V)
                $voltageJitter = (sin($hour * 0.5) * 2.2) + (mt_rand(-12, 12) / 10.0);
                $voltage = round($nominalVoltage + $voltageJitter, 2);

                // 3. Fator de Potência (PF) - demonstra conformidade com norma ANEEL (>= 0.92)
                $pf = $this->calculatePf($terminal->name, $hour);

                // 4. Corrente Elétrica (A): P / (V * PF)
                $current = round($power / max($voltage * $pf, 1.0), 3);

                // 5. Frequência (Hz): 60Hz com pequenas oscilações de rede (59.85 a 60.15 Hz)
                $frequency = round(60.0 + (mt_rand(-14, 14) / 100.0), 2);

                // 6. Energia acumulada (kWh): integração contínua e estritamente crescente
                $deltaEnergy = ($power * $deltaHours) / 1000.0;
                $accumulatedEnergy += $deltaEnergy;

                $batch[] = [
                    'terminal_id' => $terminal->id,
                    'aparelho_id' => $terminal->aparelho_id,
                    'data' => $currentDate->format('Y-m-d H:i:s'),
                    'power' => round($power, 3),
                    'voltage' => round($voltage, 3),
                    'current' => round($current, 3),
                    'energy' => round($accumulatedEnergy, 3),
                    'frequency' => round($frequency, 3),
                    'pf' => round($pf, 3),
                    'created_at' => $now,
                    'updated_at' => $now,
                ];

                if (count($batch) >= $batchSize) {
                    Dado::insert($batch);
                    $batch = [];
                }

                $currentDate->addMinutes($stepMinutes);
            }
        }

        if (!empty($batch)) {
            Dado::insert($batch);
        }
    }

    /**
     * Simula a curva de potência realista de acordo com a categoria do equipamento.
     */
    private function calculatePower(string $nome, float $maxPower, int $hour, bool $isWeekend): float
    {
        $jitter = 1.0 + (mt_rand(-35, 35) / 1000.0); // Jitter de +/- 3.5%

        // 1. Chiller / Climatização Central (ciclo térmico contínuo)
        if (str_contains($nome, 'Chiller')) {
            if ($hour >= 11 && $hour <= 16) {
                $base = $maxPower * (0.80 + 0.15 * sin(($hour - 11) / 5.0 * M_PI));
            } elseif ($hour >= 7 && $hour <= 20) {
                $base = $maxPower * 0.65;
            } else {
                $base = $maxPower * 0.35;
            }
            return max(50.0, $base * $jitter);
        }

        // 2. Sistema VRF / Ar Condicionado Escritórios
        if (str_contains($nome, 'VRF') || str_contains($nome, 'Condicionado')) {
            if ($isWeekend) {
                return 45.0 * $jitter; // Standby final de semana
            }
            if ($hour >= 8 && $hour <= 18) {
                $base = $maxPower * 0.78;
            } elseif ($hour >= 7 && $hour <= 20) {
                $base = $maxPower * 0.35;
            } else {
                $base = 45.0; // Standby noite
            }
            return max(30.0, $base * $jitter);
        }

        // 3. Máquinas Industriais (CNC e Injetora)
        if (str_contains($nome, 'CNC') || str_contains($nome, 'Injetora')) {
            if ($isWeekend) {
                return 80.0 * $jitter; // Standby final de semana
            }
            if (($hour >= 7 && $hour < 12) || ($hour >= 13 && $hour < 18)) {
                // Turno ativo de usinagem/injeção
                $base = $maxPower * (0.75 + (sin($hour) * 0.15));
            } elseif ($hour >= 12 && $hour < 13) {
                // Intervalo de almoço
                $base = $maxPower * 0.12;
            } elseif ($hour >= 18 && $hour < 22) {
                // Turno reduzido
                $base = $maxPower * 0.45;
            } else {
                $base = 80.0; // Standby noturno
            }
            return max(60.0, $base * $jitter);
        }

        // 4. Compressores Industriais
        if (str_contains($nome, 'Compressor')) {
            if ($isWeekend) {
                return 60.0 * $jitter;
            }
            if ($hour >= 7 && $hour <= 18) {
                // Ciclos de carga e alívio intermitentes
                $base = $maxPower * (0.65 + ((($hour * 7) % 5) * 0.06));
            } else {
                $base = 60.0;
            }
            return max(40.0, $base * $jitter);
        }

        // 5. Servidores e Infraestrutura de TI (Data Center 24/7 estável)
        if (str_contains($nome, 'Servidores') || str_contains($nome, 'TI') || str_contains($nome, 'Nobreak')) {
            $base = $maxPower * 0.75;
            if ($hour >= 8 && $hour <= 19 && !$isWeekend) {
                $base += ($maxPower * 0.08); // Pico de tráfego comercial
            }
            return max(150.0, $base * $jitter);
        }

        // 6. Iluminação Predial
        if (str_contains($nome, 'Iluminação')) {
            if ($isWeekend) {
                return $maxPower * 0.15 * $jitter; // Luzes de vigia
            }
            if ($hour >= 7 && $hour <= 19) {
                $base = $maxPower * 0.90;
            } else {
                $base = $maxPower * 0.15; // Luzes de vigia/segurança
            }
            return max(20.0, $base * $jitter);
        }

        // Fallback genérico
        return max(50.0, ($maxPower * 0.5) * $jitter);
    }

    /**
     * Simula o Fator de Potência (PF) destacando períodos conformes e não-conformes (norma ANEEL >= 0.92).
     */
    private function calculatePf(string $nome, int $hour): float
    {
        // Servidores e TI: fontes chaveadas de alta eficiência com PFC ativo
        if (str_contains($nome, 'Servidores') || str_contains($nome, 'Nobreak') || str_contains($nome, 'TI')) {
            return round(0.97 + (mt_rand(0, 20) / 1000.0), 3); // 0.97 a 0.99
        }

        // VRF e Iluminação LED: alta eficiência
        if (str_contains($nome, 'VRF') || str_contains($nome, 'Iluminação')) {
            return round(0.94 + (mt_rand(0, 45) / 1000.0), 3); // 0.94 a 0.985
        }

        // Máquinas industriais com motores de indução (CNC, Compressor, Injetora):
        // Em carga plena: PF conforme (0.92 a 0.95)
        // Em partidas ou cargas baixas (ex: almoço ou início da manhã): ligeiramente indutivo (0.87 a 0.91)
        if ($hour >= 9 && $hour <= 17 && $hour != 12) {
            return round(0.92 + (mt_rand(0, 35) / 1000.0), 3); // Conforme ANEEL
        }

        // Período com fator de potência indutivo reduzido (destaca a linha limite 0.92 no gráfico)
        return round(0.88 + (mt_rand(0, 35) / 1000.0), 3);
    }
}
