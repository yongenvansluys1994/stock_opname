<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Bahan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class LaporanController extends Controller
{
    public function index(Request $request)
    {
        $request->validate([
            'toko_id' => 'required|integer|exists:toko,id',
            'tanggal' => 'nullable|date_format:Y-m-d',
        ]);

        $tanggal = $request->tanggal ?? now()->toDateString();
        $tokoId = $request->toko_id;

        // Ambil semua bahan untuk toko ini
        $bahans = Bahan::where('toko_id', $tokoId)->get();

        $data = $bahans->map(function ($bahan) use ($tanggal) {
            // Hitung total masuk dan keluar pada tanggal yang diminta
            $masukHariIni = DB::table('stok_history')
                ->where('bahan_id', $bahan->id)
                ->where('tanggal', $tanggal)
                ->where('jenis', 'in')
                ->sum('jumlah') ?? 0;

            $keluarHariIni = DB::table('stok_history')
                ->where('bahan_id', $bahan->id)
                ->where('tanggal', $tanggal)
                ->where('jenis', 'out')
                ->sum('jumlah') ?? 0;

            // Hitung stok awal hari dari stok_akhir SAAT INI dikurangi transaksi hari ini
            // Ini konsisten dengan dashboard yang menampilkan stok_akhir dari database
            $stokAkhirSaatIni = $bahan->stok_akhir;
            $stokAwalHari = $stokAkhirSaatIni - $masukHariIni + $keluarHariIni;

            // Debug log untuk Saos Chili
            if (stripos($bahan->nama, 'saos') !== false || stripos($bahan->nama, 'chili') !== false) {
                \Log::info('DEBUG SAOS CHILI', [
                    'nama' => $bahan->nama,
                    'bahan_id' => $bahan->id,
                    'tanggal' => $tanggal,
                    'stok_akhir_db' => $stokAkhirSaatIni,
                    'masuk_hari_ini' => $masukHariIni,
                    'keluar_hari_ini' => $keluarHariIni,
                    'stok_awal_hari' => $stokAwalHari,
                ]);
            }

            return [
                'id' => $bahan->id,
                'nama' => $bahan->nama,
                'satuan' => $bahan->satuan,
                'stok_awal_hari' => (int)$stokAwalHari,
                'masuk' => (int)$masukHariIni,
                'keluar' => (int)$keluarHariIni,
                'stok_akhir' => (int)$stokAkhirSaatIni, // Pakai stok_akhir dari database (konsisten dengan dashboard)
            ];
        });

        $summary = [
            'total_bahan' => $data->count(),
            'total_masuk' => $data->sum('masuk'),
            'total_keluar' => $data->sum('keluar'),
        ];

        return response()->json([
            'success' => true,
            'tanggal' => $tanggal,
            'summary' => $summary,
            'data' => $data,
        ]);
    }
}
