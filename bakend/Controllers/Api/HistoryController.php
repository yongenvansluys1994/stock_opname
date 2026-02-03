<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\StokHistory;
use App\Models\Bahan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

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

    public function destroy($id)
    {
        try {
            \Log::info('Delete history request', ['id' => $id]);

            // Cari history item
            $history = StokHistory::find($id);
            if (!$history) {
                \Log::warning('History not found', ['id' => $id]);
                return response()->json([
                    'success' => false,
                    'message' => 'Riwayat transaksi tidak ditemukan'
                ], 404);
            }

            // Ambil info bahan sebelum hapus
            $bahanId = $history->bahan_id;
            $jenis = $history->jenis;
            $jumlah = $history->jumlah;

            DB::transaction(function () use ($history, $bahanId, $jenis, $jumlah) {
                // Hapus history
                $historyId = $history->id;
                $bahanNama = $history->bahan->nama ?? 'Unknown';

                // Reverse stok update
                $bahan = Bahan::lockForUpdate()->find($bahanId);
                if ($bahan) {
                    if ($jenis === 'in') {
                        // Jika IN, kurangi stok_akhir
                        $bahan->decrement('stok_akhir', $jumlah);
                        \Log::info('Reversed IN transaction', [
                            'bahan_id' => $bahanId,
                            'jumlah_dikurangi' => $jumlah,
                            'stok_akhir_baru' => $bahan->stok_akhir
                        ]);
                    } elseif ($jenis === 'out') {
                        // Jika OUT, tambah stok_akhir
                        $bahan->increment('stok_akhir', $jumlah);
                        \Log::info('Reversed OUT transaction', [
                            'bahan_id' => $bahanId,
                            'jumlah_ditambah' => $jumlah,
                            'stok_akhir_baru' => $bahan->stok_akhir
                        ]);
                    }
                }

                // Hapus history
                $history->delete();

                \Log::info('History deleted successfully', [
                    'history_id' => $historyId,
                    'bahan_nama' => $bahanNama,
                    'jenis' => $jenis,
                    'jumlah' => $jumlah
                ]);
            });

            return response()->json([
                'success' => true,
                'message' => 'Transaksi berhasil dihapus'
            ], 200);
        } catch (\Exception $e) {
            \Log::error('Error deleting history', [
                'id' => $id,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Gagal menghapus transaksi: ' . $e->getMessage()
            ], 500);
        }
    }
}
