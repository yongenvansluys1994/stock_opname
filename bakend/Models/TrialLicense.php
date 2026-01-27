<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class TrialLicense extends Model
{
    protected $fillable = [
        'device_id',
        'duration_days',
        'started_at',
        'expires_at',
        'jwt_token',
        'is_active',
    ];

    protected $casts = [
        'started_at' => 'datetime',
        'expires_at' => 'datetime',
        'is_active' => 'boolean',
    ];

    public function isExpired()
    {
        return now()->isAfter($this->expires_at);
    }
}
