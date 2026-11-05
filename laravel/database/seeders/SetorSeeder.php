<?php

namespace Database\Seeders;

use App\Models\Setor;
use App\Models\User;
use Illuminate\Database\Seeder;

class SetorSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $users = User::all();

        $setoresNomes = [
            'Produção Industrial',
            'Climatização & HVAC',
            'Data Center & TI',
            'Administrativo & Iluminação',
        ];

        foreach ($users as $user) {
            foreach ($setoresNomes as $nome) {
                Setor::firstOrCreate(
                    [
                        'name' => $nome,
                        'id_user' => $user->id,
                    ]
                );
            }
        }
    }
}
