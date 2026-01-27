<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Bahan extends Model
{
    protected $table = 'bahan';
    
    protected $fillable = [
        'toko_id',
        'nama',
        'satuan',
        'stok_awal',
        'stok_akhir',
        'batas_harian',
        'jeda_hari', // Jeda minimum pengambilan (dalam hari)
    ];

    protected $casts = [
        'stok_awal' => 'integer',
        'stok_akhir' => 'integer',
        'batas_harian' => 'integer',
        'jeda_hari' => 'integer',
    ];

    public function toko(): BelongsTo
    {
        return $this->belongsTo(Toko::class, 'toko_id');
    }

    public function stokHistory(): HasMany
    {
        return $this->hasMany(StokHistory::class, 'bahan_id');
    }
}
