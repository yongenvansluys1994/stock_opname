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
        Schema::table('bahan', function (Blueprint $table) {
            // Tambah kolom jeda_hari setelah batas_harian
            // Default 0 = tanpa jeda (boleh ambil kapan saja)
            $table->integer('jeda_hari')->default(0)->after('batas_harian');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('bahan', function (Blueprint $table) {
            $table->dropColumn('jeda_hari');
        });
    }
};
