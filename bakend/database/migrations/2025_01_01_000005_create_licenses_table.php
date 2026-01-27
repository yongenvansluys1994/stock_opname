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
        Schema::create('licenses', function (Blueprint $table) {
            $table->id();
            $table->string('license_key', 255)->unique();
            $table->string('plan', 50)->default('pro');
            $table->enum('status', ['active', 'inactive', 'expired'])->default('active');
            $table->integer('max_devices')->default(1);
            $table->string('bound_device_id', 255)->nullable();
            $table->timestamp('bound_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
            
            $table->index('license_key', 'idx_license_key');
            $table->index('status', 'idx_status');
            $table->index('bound_device_id', 'idx_device');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('licenses');
    }
};
