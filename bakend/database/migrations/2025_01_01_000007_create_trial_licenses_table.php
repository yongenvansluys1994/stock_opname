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
        Schema::create('trial_licenses', function (Blueprint $table) {
            $table->id();
            $table->string('device_id', 255)->unique();
            $table->integer('duration_days')->default(14);
            $table->timestamp('started_at')->useCurrent();
            $table->timestamp('expires_at');
            $table->text('jwt_token')->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();
            
            $table->index('device_id', 'idx_device');
            $table->index('expires_at', 'idx_expires');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('trial_licenses');
    }
};
