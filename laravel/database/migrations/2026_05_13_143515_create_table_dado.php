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
        Schema::create('dados', function (Blueprint $table) {
            $table->id();
            $table->foreignId('terminal_id')->constrained('terminals')->onDelete('cascade');
            $table->foreignId('aparelho_id')->constrained('aparelhos')->onDelete('cascade');
            $table->dateTime('data');
            $table->decimal('power', 8, 3);
            $table->decimal('voltage', 8, 3);
            $table->decimal('current', 8, 3);
            $table->decimal('energy', 8, 3);
            $table->decimal('frequency', 8, 3);
            $table->decimal('pf', 8, 3);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('dados');
    }
};
