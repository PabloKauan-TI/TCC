<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Usuário principal (Pablo)
        User::updateOrCreate(
            ['email' => 'pablo@example.com'],
            [
                'name' => 'Pablo',
                'password' => Hash::make('P4bl01234.'),
                'taxa' => 0.85,
            ]
        );

        // Usuário de demonstração para testes rápidos
        User::updateOrCreate(
            ['email' => 'admin@pulseenergy.com'],
            [
                'name' => 'Administrador Pulse',
                'password' => Hash::make('password123'),
                'taxa' => 0.85,
            ]
        );
    }
}
