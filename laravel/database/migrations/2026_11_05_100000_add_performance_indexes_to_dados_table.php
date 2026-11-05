<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('dados', function (Blueprint $table) {
            // Índices compostos para acelerar consultas analíticas de séries temporais e evitar I/O bottleneck
            $table->index(['terminal_id', 'data'], 'idx_dados_terminal_data');
            $table->index(['aparelho_id', 'data'], 'idx_dados_aparelho_data');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('dados', function (Blueprint $table) {
            $table->dropIndex('idx_dados_terminal_data');
            $table->dropIndex('idx_dados_aparelho_data');
        });
    }
};
