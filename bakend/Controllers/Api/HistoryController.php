<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\StokHistory;
use Illuminate\Http\Request;

class HistoryController extends Controller
{
    public function index(Request $request)
    {
        $request->validate([
            'toko_id' => 'required|integer|exists:toko,id',
            'tanggal' => 'nullable|date_format:Y-m-d',
        ]);

        $tanggal = $request->tanggal ?? now()->toDateString();
        $tokoId = $request->toko_id;

        $history = StokHistory::join('bahan', 'stok_history.bahan_id', '=', 'bahan.id')
            ->where('bahan.toko_id', $tokoId)
            ->whereDate('stok_history.tanggal', $tanggal)
            ->select([
                'stok_history.id',
                'stok_history.bahan_id',
                'bahan.nama as bahan_nama',
                'bahan.satuan',
                'stok_history.jenis',
                'stok_history.jumlah',
                'stok_history.keterangan',
                'stok_history.user_name',
                'stok_history.tanggal',
                'stok_history.created_at',
            ])
            ->orderByDesc('stok_history.created_at')
            ->get();

        $summary = [
            'total_transaksi' => $history->count(),
            'total_masuk' => $history->where('jenis', 'in')->sum('jumlah'),
            'total_keluar' => $history->where('jenis', 'out')->sum('jumlah'),
        ];

        return response()->json([
            'success' => true,
            'message' => 'Data history berhasil diambil',
            'data' => [
                'tanggal' => $tanggal,
                'summary' => $summary,
                'data' => $history,
            ]
        ]);
    }
}
