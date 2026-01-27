<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class License extends Model
{
    protected $fillable = [
        'license_key',
        'plan',
        'status',
        'max_devices',
        'bound_device_id',
        'bound_at',
        'expires_at',
    ];

    protected $casts = [
        'bound_at' => 'datetime',
        'expires_at' => 'datetime',
    ];

    public function activations()
    {
        return $this->hasMany(LicenseActivation::class);
    }

    public function activeActivations()
    {
        return $this->hasMany(LicenseActivation::class)->whereNull('deactivated_at');
    }

    public function isExpired()
    {
        return $this->expires_at && now()->isAfter($this->expires_at);
    }

    public function isBound()
    {
        return !is_null($this->bound_device_id);
    }

    public function canActivateOnDevice($deviceId)
    {
        if ($this->status !== 'active') return false;
        if ($this->isExpired()) return false;
        if ($this->bound_device_id && $this->bound_device_id !== $deviceId) return false;
        
        $activeCount = $this->activeActivations()->count();
        return $activeCount < $this->max_devices;
    }
}
