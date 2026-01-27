<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Bahan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class TransferBahanController extends Controller
{
    /**
     * Transfer bahan dari toko sumber ke toko tujuan
     * 
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function transferBahan(Request $request)
    {
        try {
            // Validasi input
            $validated = $request->validate([
                'source_toko_id' => 'required|integer|exists:toko,id',
                'target_toko_id' => 'required|integer|exists:toko,id',
                'bahan_ids' => 'required|array|min:1',
                'bahan_ids.*' => 'integer|exists:bahan,id',
            ]);

            $sourceTokoId = $validated['source_toko_id'];
            $targetTokoId = $validated['target_toko_id'];
            $bahanIds = $validated['bahan_ids'];

            // Validasi: source dan target tidak boleh sama
            if ($sourceTokoId === $targetTokoId) {
                return response()->json([
                    'success' => false,
                    'message' => 'Toko sumber dan tujuan tidak boleh sama',
                ], 400);
            }

            Log::info('Transfer Bahan Request', [
                'source_toko_id' => $sourceTokoId,
                'target_toko_id' => $targetTokoId,
                'bahan_ids' => $bahanIds,
            ]);

            DB::beginTransaction();

            $transferredBahan = [];
            $errors = [];

            foreach ($bahanIds as $bahanId) {
                // Cari bahan di toko sumber
                $sourceBahan = Bahan::where('id', $bahanId)
                    ->where('toko_id', $sourceTokoId)
                    ->first();

                if (!$sourceBahan) {
                    $errors[] = "Bahan ID $bahanId tidak ditemukan di toko sumber";
                    continue;
                }

                // Cek apakah bahan dengan nama yang sama sudah ada di toko tujuan
                $targetBahan = Bahan::where('nama', $sourceBahan->nama)
                    ->where('toko_id', $targetTokoId)
                    ->first();

                if ($targetBahan) {
                    // Jika sudah ada, skip dan tambahkan ke errors
                    $errors[] = "Bahan {$sourceBahan->nama} sudah ada di cabang tujuan, dilewati";
                    continue;
                } else {
                    // Jika belum ada, copy bahan ke toko tujuan
                    $newBahan = new Bahan();
                    $newBahan->toko_id = $targetTokoId;
                    $newBahan->nama = $sourceBahan->nama;
                    $newBahan->satuan = $sourceBahan->satuan;
                    $newBahan->stok_awal = $sourceBahan->stok_akhir; // Stok awal = stok akhir dari source
                    $newBahan->stok_akhir = $sourceBahan->stok_akhir;
                    $newBahan->save();

                    $transferredBahan[] = [
                        'action' => 'created',
                        'nama' => $newBahan->nama,
                        'jumlah' => $newBahan->stok_akhir,
                        'satuan' => $newBahan->satuan,
                        'target_id' => $newBahan->id,
                    ];
                }

                Log::info("Bahan transferred: {$sourceBahan->nama} ({$sourceBahan->stok_akhir} {$sourceBahan->satuan})");
            }

            DB::commit();

            $message = count($transferredBahan) . ' bahan berhasil ditransfer';
            if (!empty($errors)) {
                $message .= '. ' . count($errors) . ' bahan gagal: ' . implode(', ', $errors);
            }

            return response()->json([
                'success' => true,
                'message' => $message,
                'data' => [
                    'transferred' => $transferredBahan,
                    'errors' => $errors,
                    'total_success' => count($transferredBahan),
                    'total_failed' => count($errors),
                ],
            ], 200);

        } catch (\Illuminate\Validation\ValidationException $e) {
            DB::rollBack();
            Log::error('Validation error in transferBahan', [
                'errors' => $e->errors(),
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $e->errors(),
            ], 422);

        } catch (\Exception $e) {
            DB::rollBack();
            Log::error('Error in transferBahan', [
                'message' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan: ' . $e->getMessage(),
            ], 500);
        }
    }
}
