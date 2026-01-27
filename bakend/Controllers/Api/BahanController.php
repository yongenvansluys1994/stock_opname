<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Bahan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BahanController extends Controller
{
    public function index(Request $request)
    {
        try {
            $request->validate([
                'toko_id' => 'required|integer|exists:toko,id'
            ]);

            $tokoId = $request->toko_id;

            \Log::info('Fetching bahan for toko', ['toko_id' => $tokoId]);

            $bahan = Bahan::where('toko_id', $tokoId)
                ->select([
                    'id', 'nama', 'satuan', 'stok_awal', 'stok_akhir', 'batas_harian', 'jeda_hari',
                    DB::raw('(SELECT COALESCE(SUM(jumlah), 0)
                              FROM stok_history
                              WHERE bahan_id = bahan.id
                              AND jenis = "out"
                              AND DATE(tanggal) = CURDATE()) as stok_out_hari_ini'),
                    DB::raw('(SELECT tanggal
                              FROM stok_history
                              WHERE bahan_id = bahan.id
                              AND jenis = "out"
                              ORDER BY tanggal DESC, created_at DESC
                              LIMIT 1) as tanggal_pengambilan_terakhir')
                ])
                ->orderBy('nama')
                ->get();

            // Debug log untuk Saos Chili
            $saosChili = $bahan->first(function ($item) {
                return stripos($item->nama, 'saos') !== false || stripos($item->nama, 'chili') !== false;
            });
            if ($saosChili) {
                \Log::info('DEBUG DASHBOARD SAOS CHILI', [
                    'nama' => $saosChili->nama,
                    'bahan_id' => $saosChili->id,
                    'stok_akhir' => $saosChili->stok_akhir,
                    'stok_awal' => $saosChili->stok_awal,
                    'stok_out_hari_ini' => $saosChili->stok_out_hari_ini,
                ]);
            }

            \Log::info('Bahan fetched successfully', ['count' => $bahan->count()]);

            return response()->json($bahan);
        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation error in index bahan', ['errors' => $e->errors()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Error fetching bahan', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Error fetching bahan: ' . $e->getMessage()
            ], 500);
        }
    }

    public function store(Request $request)
    {
        try {
            \Log::info('Create bahan request', ['data' => $request->all()]);

            $request->validate([
                'toko_id' => 'required|integer|exists:toko,id',
                'nama' => 'required|string|max:255',
                'satuan' => 'required|string|max:50',
                'stok_awal' => 'required|integer|min:0',
                'batas_harian' => 'required|integer|min:0',
                'jeda_hari' => 'nullable|integer|min:0', // Jeda pengambilan (opsional)
            ]);

            $bahan = Bahan::create([
                'toko_id' => $request->toko_id,
                'nama' => $request->nama,
                'satuan' => $request->satuan,
                'stok_awal' => $request->stok_awal,
                'stok_akhir' => $request->stok_awal, // stok_akhir = stok_awal initially
                'batas_harian' => $request->batas_harian,
                'jeda_hari' => $request->input('jeda_hari', 0), // Default 0 jika tidak diisi
            ]);

            \Log::info('Bahan created successfully', ['bahan' => $bahan]);

            return response()->json([
                'success' => true,
                'message' => 'Bahan berhasil ditambahkan',
                'data' => $bahan
            ], 201);
        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation error in store bahan', ['errors' => $e->errors()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Error creating bahan', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Error creating bahan: ' . $e->getMessage()
            ], 500);
        }
    }

    public function update(Request $request, $id)
    {
        try {
            \Log::info('Update bahan request', [
                'id' => $id,
                'data' => $request->all()
            ]);

            // stok_awal sekarang OPTIONAL (nullable) - hanya dikirim jika ada perubahan
            $request->validate([
                'nama' => 'required|string|max:255',
                'satuan' => 'required|string|max:50',
                'stok_awal' => 'nullable|integer|min:0', // Nullable - opsional
                'stok_akhir' => 'nullable|integer|min:0',
                'batas_harian' => 'required|integer|min:0',
                'jeda_hari' => 'nullable|integer|min:0', // Jeda pengambilan (opsional)
            ]);

            $bahan = Bahan::findOrFail($id);

            // Cek apakah stok_awal dikirim dari request
            $stokAwalDikirim = $request->has('stok_awal');
            $stokAwalLama = $bahan->stok_awal;
            $stokAwalBaru = $request->input('stok_awal');
            $stokAwalBerubah = $stokAwalDikirim && ($stokAwalLama != $stokAwalBaru);

            // Update bahan - HANYA update stok_awal jika dikirim dari request
            $updateData = [
                'nama' => $request->nama,
                'satuan' => $request->satuan,
                'batas_harian' => $request->batas_harian,
                'jeda_hari' => $request->input('jeda_hari', 0), // Default 0 jika tidak diisi
            ];

            // HANYA update stok_awal jika dikirim dari request
            if ($stokAwalDikirim) {
                $updateData['stok_awal'] = $stokAwalBaru;
            }

            // HANYA reset stok_akhir jika stok_awal berubah
            if ($stokAwalBerubah) {
                $updateData['stok_akhir'] = $stokAwalBaru;
            }

            $bahan->update($updateData);

            // Jika stok_awal berubah, hapus SEMUA history stok
            // Ini untuk reset perhitungan stok mulai dari nilai stok_awal yang baru
            if ($stokAwalBerubah) {
                $deletedCount = DB::table('stok_history')
                    ->where('bahan_id', $bahan->id)
                    ->delete(); // Hapus SEMUA history tanpa filter tanggal

                \Log::info('Stok history deleted due to stok_awal change', [
                    'bahan_id' => $bahan->id,
                    'bahan_nama' => $bahan->nama,
                    'stok_awal_lama' => $stokAwalLama,
                    'stok_awal_baru' => $stokAwalBaru,
                    'deleted_history_count' => $deletedCount
                ]);
            }

            // Refresh model to get updated data
            $bahan->refresh();

            \Log::info('Bahan updated successfully', ['bahan' => $bahan]);

            return response()->json([
                'success' => true,
                'message' => 'Bahan berhasil diupdate' . ($stokAwalBerubah ? '. Stok awal berubah, history lama telah direset.' : ''),
                'data' => $bahan
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            $errors = $e->errors();
            $errorMessages = [];
            foreach ($errors as $field => $messages) {
                $errorMessages[] = "$field: " . implode(', ', $messages);
            }
            $errorMessage = implode('; ', $errorMessages);

            \Log::error('Validation error in update bahan', [
                'errors' => $errors
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Validation error: ' . $errorMessage,
                'errors' => $errors
            ], 422);
        } catch (\Illuminate\Database\Eloquent\ModelNotFoundException $e) {
            \Log::error('Bahan not found', ['id' => $id]);
            return response()->json([
                'success' => false,
                'message' => 'Bahan tidak ditemukan'
            ], 404);
        } catch (\Exception $e) {
            \Log::error('Error updating bahan', [
                'id' => $id,
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Error updating bahan: ' . $e->getMessage()
            ], 500);
        }
    }

    public function destroy($id)
    {
        try {
            \Log::info('Delete bahan request', ['id' => $id]);
            
            $bahan = Bahan::findOrFail($id);
            $bahan->delete();

            \Log::info('Bahan deleted successfully', ['id' => $id]);

            return response()->json([
                'success' => true,
                'message' => 'Bahan berhasil dihapus'
            ], 200);
        } catch (\Illuminate\Database\Eloquent\ModelNotFoundException $e) {
            \Log::error('Bahan not found for delete', ['id' => $id]);
            return response()->json([
                'success' => false,
                'message' => 'Bahan tidak ditemukan'
            ], 404);
        } catch (\Exception $e) {
            \Log::error('Error deleting bahan', [
                'id' => $id,
                'error' => $e->getMessage()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Error deleting bahan: ' . $e->getMessage()
            ], 500);
        }
    }
}
