<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Toko extends Model
{
    protected $table = 'toko';
    
    protected $fillable = [
        'nama_toko',
        'alamat',
        'telepon',
        'owner_id',
        'license_token',
    ];

    public function users(): HasMany
    {
        return $this->hasMany(User::class, 'toko_id');
    }

    public function bahan(): HasMany
    {
        return $this->hasMany(Bahan::class, 'toko_id');
    }
}
