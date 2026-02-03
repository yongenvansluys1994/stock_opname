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

            // Hitung stok awal hari yang sebenarnya
            // = stok_awal_original + (total IN sebelum tanggal ini) - (total OUT sebelum tanggal ini)
            $masukSebelumHariIni = DB::table('stok_history')
                ->where('bahan_id', $bahan->id)
                ->where('tanggal', '<', $tanggal)
                ->where('jenis', 'in')
                ->sum('jumlah') ?? 0;

            $keluarSebelumHariIni = DB::table('stok_history')
                ->where('bahan_id', $bahan->id)
                ->where('tanggal', '<', $tanggal)
                ->where('jenis', 'out')
                ->sum('jumlah') ?? 0;

            $stokAwalHari = $bahan->stok_awal + $masukSebelumHariIni - $keluarSebelumHariIni;

            // Hitung stok akhir secara konsisten untuk SEMUA tanggal (termasuk hari ini)
            // Rumus: stok_awal_hari + masuk_hari_ini - keluar_hari_ini
            // Ini memastikan kalkulasi selalu akurat dan konsisten
            $stokAkhirHariIni = $stokAwalHari + $masukHariIni - $keluarHariIni;

            // DEBUG: Untuk Ayam CU 10
            if (stripos($bahan->nama, 'ayam') !== false && stripos($bahan->nama, 'cu 10') !== false) {
                \Log::info('DEBUG AYAM CU 10', [
                    'nama' => $bahan->nama,
                    'bahan_id' => $bahan->id,
                    'tanggal' => $tanggal,
                    'stok_awal_db' => $bahan->stok_awal,
                    'stok_akhir_db' => $bahan->stok_akhir,
                    'stok_awal_hari' => $stokAwalHari,
                    'masuk_hari_ini' => $masukHariIni,
                    'keluar_hari_ini' => $keluarHariIni,
                    'stok_akhir_hari_ini' => $stokAkhirHariIni,
                    'selisih_dengan_db' => $stokAkhirHariIni - $bahan->stok_akhir,
                ]);
            }

            // Debug log untuk Saos Chili
            if (stripos($bahan->nama, 'saos') !== false || stripos($bahan->nama, 'chili') !== false) {
                \Log::info('DEBUG SAOS CHILI', [
                    'nama' => $bahan->nama,
                    'bahan_id' => $bahan->id,
                    'tanggal' => $tanggal,
                    'stok_awal_db' => $bahan->stok_awal,
                    'stok_akhir_db' => $bahan->stok_akhir,
                    'masuk_sebelum' => $masukSebelumHariIni,
                    'keluar_sebelum' => $keluarSebelumHariIni,
                    'stok_awal_hari' => $stokAwalHari,
                    'masuk_hari_ini' => $masukHariIni,
                    'keluar_hari_ini' => $keluarHariIni,
                    'stok_akhir_hari_ini' => $stokAkhirHariIni,
                ]);
            }

            return [
                'id' => $bahan->id,
                'nama' => $bahan->nama,
                'satuan' => $bahan->satuan,
                'stok_awal_hari' => (int)$stokAwalHari,
                'masuk' => (int)$masukHariIni,
                'keluar' => (int)$keluarHariIni,
                'stok_akhir' => (int)$stokAkhirHariIni, // Stok akhir pada hari tersebut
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
