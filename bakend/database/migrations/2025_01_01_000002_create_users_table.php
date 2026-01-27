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
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('toko_id');
            $table->string('username')->unique();
            $table->string('nama');
            $table->string('password');
            $table->enum('role', ['owner', 'admin', 'pegawai'])->default('pegawai');
            $table->boolean('is_active')->default(true);
            $table->boolean('is_trial')->default(true);
            $table->timestamp('trial_expires_at')->nullable();
            $table->text('license_token')->nullable();
            $table->string('license_key', 100)->nullable();
            $table->timestamp('license_activated_at')->nullable();
            $table->text('last_device_id')->nullable();
            $table->timestamps();
            
            $table->index('toko_id', 'idx_toko');
            $table->index('username', 'idx_username');
            
            $table->foreign('toko_id')->references('id')->on('toko')->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('users');
    }
};
