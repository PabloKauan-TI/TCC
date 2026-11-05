<?php

namespace Database\Seeders;

use App\Models\Aparelho;
use App\Models\Terminal;
use App\Models\User;
use Illuminate\Database\Seeder;

class TerminalSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();

        $terminaisConfig = [
            'Torno CNC Romi D800' => [
                'name' => 'Terminal CNC 01',
                'mac_prefix' => 'AA:BB:CC:11',
                'ssid' => 'PulseNet_Prod',
            ],
            'Compressor Schulz SRP 4015' => [
                'name' => 'Terminal Compressor 01',
                'mac_prefix' => 'AA:BB:CC:12',
                'ssid' => 'PulseNet_Prod',
            ],
            'Injetora KraussMaffei 120T' => [
                'name' => 'Terminal Injetora 01',
                'mac_prefix' => 'AA:BB:CC:13',
                'ssid' => 'PulseNet_Prod',
            ],
            'Chiller Central Carrier 30XA' => [
                'name' => 'Terminal Chiller Central',
                'mac_prefix' => 'AA:BB:CC:21',
                'ssid' => 'PulseNet_HVAC',
            ],
            'Sistema VRF Daikin Inverter' => [
                'name' => 'Terminal VRF Escritórios',
                'mac_prefix' => 'AA:BB:CC:22',
                'ssid' => 'PulseNet_HVAC',
            ],
            'Servidores Rack Dell PowerEdge' => [
                'name' => 'Terminal Servidores TI',
                'mac_prefix' => 'AA:BB:CC:31',
                'ssid' => 'PulseNet_IT',
            ],
            'Nobreak Senoidal APC 20kVA' => [
                'name' => 'Terminal Nobreak TI',
                'mac_prefix' => 'AA:BB:CC:32',
                'ssid' => 'PulseNet_IT',
            ],
            'Iluminação LED Predial' => [
                'name' => 'Terminal Iluminação Geral',
                'mac_prefix' => 'AA:BB:CC:41',
                'ssid' => 'PulseNet_Adm',
            ],
        ];

        foreach ($users as $user) {
            $userHex = str_pad(dechex($user->id), 2, '0', STR_PAD_LEFT);

            foreach ($terminaisConfig as $aparelhoNome => $config) {
                $aparelho = Aparelho::where('name', $aparelhoNome)
                    ->where('user_id', $user->id)
                    ->first();

                if (!$aparelho) {
                    continue;
                }

                $mac = "{$config['mac_prefix']}:{$userHex}:01";

                Terminal::updateOrCreate(
                    [
                        'mac' => $mac,
                    ],
                    [
                        'name' => $config['name'],
                        'ssid' => $config['ssid'],
                        'password' => 'Pulse123#',
                        'aparelho_id' => $aparelho->id,
                        'setor_id' => $aparelho->setor_id,
                        'user_id' => $user->id,
                    ]
                );
            }
        }
    }
}
