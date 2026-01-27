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
        Schema::create('stok_history', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('bahan_id');
            $table->enum('jenis', ['in', 'out']);
            $table->integer('jumlah');
            $table->text('keterangan')->nullable();
            $table->string('user_name')->nullable();
            $table->date('tanggal');
            $table->timestamps();
            
            $table->index('bahan_id', 'idx_bahan');
            $table->index('tanggal', 'idx_tanggal');
            $table->index('jenis', 'idx_jenis');
            
            $table->foreign('bahan_id')->references('id')->on('bahan')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('stok_history');
    }
};
