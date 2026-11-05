<?php

namespace Database\Seeders;

use App\Models\Aparelho;
use App\Models\Setor;
use App\Models\User;
use Illuminate\Database\Seeder;

class AparelhoSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();

        $aparelhosPorSetor = [
            'Produção Industrial' => [
                [
                    'name' => 'Torno CNC Romi D800',
                    'power' => 7500.0,
                    'voltage' => 220.0,
                    'marca' => 'Romi',
                ],
                [
                    'name' => 'Compressor Schulz SRP 4015',
                    'power' => 4500.0,
                    'voltage' => 220.0,
                    'marca' => 'Schulz',
                ],
                [
                    'name' => 'Injetora KraussMaffei 120T',
                    'power' => 6200.0,
                    'voltage' => 220.0,
                    'marca' => 'KraussMaffei',
                ],
            ],
            'Climatização & HVAC' => [
                [
                    'name' => 'Chiller Central Carrier 30XA',
                    'power' => 8500.0,
                    'voltage' => 220.0,
                    'marca' => 'Carrier',
                ],
                [
                    'name' => 'Sistema VRF Daikin Inverter',
                    'power' => 3200.0,
                    'voltage' => 220.0,
                    'marca' => 'Daikin',
                ],
            ],
            'Data Center & TI' => [
                [
                    'name' => 'Servidores Rack Dell PowerEdge',
                    'power' => 2400.0,
                    'voltage' => 220.0,
                    'marca' => 'Dell',
                ],
                [
                    'name' => 'Nobreak Senoidal APC 20kVA',
                    'power' => 3800.0,
                    'voltage' => 220.0,
                    'marca' => 'Schneider Electric',
                ],
            ],
            'Administrativo & Iluminação' => [
                [
                    'name' => 'Iluminação LED Predial',
                    'power' => 1200.0,
                    'voltage' => 220.0,
                    'marca' => 'Philips',
                ],
            ],
        ];

        foreach ($users as $user) {
            foreach ($aparelhosPorSetor as $setorNome => $aparelhos) {
                $setor = Setor::where('name', $setorNome)
                    ->where('id_user', $user->id)
                    ->first();

                if (!$setor) {
                    continue;
                }

                foreach ($aparelhos as $data) {
                    Aparelho::updateOrCreate(
                        [
                            'name' => $data['name'],
                            'user_id' => $user->id,
                        ],
                        [
                            'power' => $data['power'],
                            'voltage' => $data['voltage'],
                            'marca' => $data['marca'],
                            'setor_id' => $setor->id,
                        ]
                    );
                }
            }
        }
    }
}
