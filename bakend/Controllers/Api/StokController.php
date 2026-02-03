<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Bahan;
use App\Models\StokHistory;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class StokController extends Controller
{
    public function stokIn(Request $request)
    {
        try {
            // Log raw request for debugging
            \Log::info('Stok IN - Raw request received', [
                'all_data' => $request->all(),
                'content' => $request->getContent(),
            ]);

            $request->validate([
                'bahan_id' => 'required|integer|exists:bahan,id',
                'jumlah' => 'required|integer|min:1',
                'keterangan' => 'nullable|string',
                'user_name' => 'nullable|string',
                'tanggal' => 'nullable|date_format:Y-m-d',
            ]);

            // Use tanggal from request (device local date) or fallback to server date
            $tanggal = $request->tanggal;
            if (empty($tanggal)) {
                // Fallback: use server date with Asia/Jakarta timezone
                try {
                    $tanggal = \Carbon\Carbon::now('Asia/Jakarta')->toDateString();
                } catch (\Exception $e) {
                    // If timezone fails, use default
                    $tanggal = \Carbon\Carbon::now()->toDateString();
                }
            }

            \Log::info('Stok IN request validated', [
                'bahan_id' => $request->bahan_id,
                'jumlah' => $request->jumlah,
                'user_name' => $request->user_name,
                'tanggal_request' => $request->tanggal,
                'tanggal_used' => $tanggal
            ]);

            // PROTEKSI DOUBLE SUBMIT: Cek apakah ada transaksi identik dalam 5 detik terakhir
            $bahanId = $request->bahan_id;
            $jumlah = $request->jumlah;
            $userName = $request->user_name;
            $fiveSecondsAgo = \Carbon\Carbon::now()->subSeconds(5);

            $duplicateCheck = DB::table('stok_history')
                ->where('bahan_id', $bahanId)
                ->where('jenis', 'in')
                ->where('jumlah', $jumlah)
                ->where('tanggal', $tanggal)
                ->where('user_name', $userName)
                ->where('created_at', '>=', $fiveSecondsAgo)
                ->first();

            if ($duplicateCheck) {
                \Log::warning('Double submit terdeteksi dan dicegah (Stok IN)', [
                    'bahan_id' => $bahanId,
                    'jumlah' => $jumlah,
                    'user_name' => $userName,
                    'duplicate_created_at' => $duplicateCheck->created_at,
                    'current_time' => \Carbon\Carbon::now(),
                ]);

                return response()->json([
                    'success' => true,
                    'message' => 'Stok berhasil ditambahkan',
                    'note' => 'Terdeteksi duplicate request, data sudah ada'
                ], 200);
            }

            DB::transaction(function () use ($request, $tanggal) {
                // Update stok_akhir
                $bahan = Bahan::lockForUpdate()->findOrFail($request->bahan_id);
                $stokSebelum = $bahan->stok_akhir;
                $bahan->increment('stok_akhir', $request->jumlah);

                \Log::info('Stok updated', [
                    'bahan_id' => $bahan->id,
                    'stok_sebelum' => $stokSebelum,
                    'stok_sesudah' => $bahan->stok_akhir,
                    'tanggal' => $tanggal
                ]);

                // Insert history
                StokHistory::create([
                    'bahan_id' => $request->bahan_id,
                    'jenis' => 'in',
                    'jumlah' => $request->jumlah,
                    'keterangan' => $request->keterangan,
                    'user_name' => $request->user_name,
                    'tanggal' => $tanggal,
                ]);
            });

            return response()->json([
                'success' => true,
                'message' => 'Stok berhasil ditambahkan'
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation error in stokIn', ['errors' => $e->errors()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Error in stokIn', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Gagal menambahkan stok: ' . $e->getMessage()
            ], 500);
        }
    }

    public function stokOut(Request $request)
    {
        try {
            // Log raw request for debugging
            \Log::info('Stok OUT - Raw request received', [
                'all_data' => $request->all(),
                'content' => $request->getContent(),
            ]);

            $request->validate([
                'bahan_id' => 'required|integer|exists:bahan,id',
                'jumlah' => 'required|integer|min:1',
                'keterangan' => 'nullable|string',
                'user_name' => 'nullable|string',
                'tanggal' => 'nullable|date_format:Y-m-d',
            ]);

            // Use tanggal from request (device local date) or fallback to server date
            $tanggal = $request->tanggal;
            if (empty($tanggal)) {
                // Fallback: use server date with Asia/Jakarta timezone
                try {
                    $tanggal = \Carbon\Carbon::now('Asia/Jakarta')->toDateString();
                } catch (\Exception $e) {
                    // If timezone fails, use default
                    $tanggal = \Carbon\Carbon::now()->toDateString();
                }
            }

            \Log::info('Stok OUT request validated', [
                'bahan_id' => $request->bahan_id,
                'jumlah' => $request->jumlah,
                'user_name' => $request->user_name,
                'tanggal_request' => $request->tanggal,
                'tanggal_used' => $tanggal
            ]);

            // PROTEKSI DOUBLE SUBMIT: Cek apakah ada transaksi identik dalam 5 detik terakhir
            $bahanId = $request->bahan_id;
            $jumlah = $request->jumlah;
            $userName = $request->user_name;
            $fiveSecondsAgo = \Carbon\Carbon::now()->subSeconds(5);

            $duplicateCheck = DB::table('stok_history')
                ->where('bahan_id', $bahanId)
                ->where('jenis', 'out')
                ->where('jumlah', $jumlah)
                ->where('tanggal', $tanggal)
                ->where('user_name', $userName)
                ->where('created_at', '>=', $fiveSecondsAgo)
                ->first();

            if ($duplicateCheck) {
                \Log::warning('Double submit terdeteksi dan dicegah', [
                    'bahan_id' => $bahanId,
                    'jumlah' => $jumlah,
                    'user_name' => $userName,
                    'duplicate_created_at' => $duplicateCheck->created_at,
                    'current_time' => \Carbon\Carbon::now(),
                ]);

                return response()->json([
                    'success' => true,
                    'message' => 'Transaksi berhasil disimpan',
                    'note' => 'Terdeteksi duplicate request, data sudah ada'
                ], 200);
            }

            DB::transaction(function () use ($request, $tanggal) {
                // Lock and check stock
                $bahan = Bahan::lockForUpdate()->findOrFail($request->bahan_id);

                // CEK 1: Validasi Jeda Pengambilan (HANYA jika batas harian HABIS)
                if ($bahan->jeda_hari > 0) {
                    // Cek total pengambilan HARI INI
                    $totalAmbilHariIni = StokHistory::where('bahan_id', $bahan->id)
                        ->where('jenis', 'out')
                        ->where('tanggal', $tanggal)
                        ->sum('jumlah');

                    // Hitung sisa batas harian
                    $sisaBatasHarian = $bahan->batas_harian - $totalAmbilHariIni;

                    // Jika sisa batas harian sudah HABIS atau akan habis setelah pengambilan ini
                    // maka cek apakah perlu enforce jeda
                    if ($sisaBatasHarian <= 0 || ($sisaBatasHarian - $request->jumlah) <= 0) {
                        // Batas harian habis/habis setelah ini, cek jeda dari pengambilan terakhir
                        $pengambilanTerakhir = StokHistory::where('bahan_id', $bahan->id)
                            ->where('jenis', 'out')
                            ->orderBy('tanggal', 'desc')
                            ->orderBy('created_at', 'desc')
                            ->first();

                        if ($pengambilanTerakhir) {
                            // Hitung selisih hari dari pengambilan terakhir
                            $tanggalTerakhir = \Carbon\Carbon::parse($pengambilanTerakhir->tanggal)->startOfDay();
                            $tanggalHariIni = \Carbon\Carbon::parse($tanggal)->startOfDay();
                            $selisihHari = $tanggalTerakhir->diffInDays($tanggalHariIni);

                            // Jika selisih hari masih kurang dari jeda yang ditentukan
                            if ($selisihHari < $bahan->jeda_hari) {
                                $hariTersisa = $bahan->jeda_hari - $selisihHari;
                                \Log::warning('Jeda pengambilan belum terpenuhi (batas harian habis)', [
                                    'bahan_id' => $bahan->id,
                                    'bahan_nama' => $bahan->nama,
                                    'batas_harian' => $bahan->batas_harian,
                                    'total_hari_ini' => $totalAmbilHariIni,
                                    'jeda_hari' => $bahan->jeda_hari,
                                    'selisih_hari' => $selisihHari,
                                    'hari_tersisa' => $hariTersisa,
                                    'tanggal_terakhir' => $pengambilanTerakhir->tanggal,
                                    'tanggal_hari_ini' => $tanggal
                                ]);

                                $tanggalBolehAmbil = \Carbon\Carbon::parse($tanggalTerakhir)->addDays($bahan->jeda_hari);
                                $pesanJeda = "Batas harian habis. ";
                                $pesanJeda .= "Terakhir diambil pada " . $tanggalTerakhir->locale('id')->translatedFormat('d M Y') . ". ";
                                $pesanJeda .= "Dengan jeda " . $bahan->jeda_hari . " hari, ";
                                $pesanJeda .= "baru bisa mengambil lagi tanggal " . $tanggalBolehAmbil->locale('id')->translatedFormat('d M Y') . ".";

                                throw new \Exception($pesanJeda);
                            }
                        }
                    }
                }

                // CEK 2: Validasi Stok Cukup
                if ($bahan->stok_akhir < $request->jumlah) {
                    \Log::warning('Stok tidak cukup', [
                        'bahan_id' => $bahan->id,
                        'stok_tersedia' => $bahan->stok_akhir,
                        'jumlah_diminta' => $request->jumlah
                    ]);
                    throw new \Exception('Stok tidak cukup. Tersedia: ' . $bahan->stok_akhir . ', Diminta: ' . $request->jumlah);
                }

                $stokSebelum = $bahan->stok_akhir;
                // Update stok_akhir
                $bahan->decrement('stok_akhir', $request->jumlah);

                \Log::info('Stok OUT updated', [
                    'bahan_id' => $bahan->id,
                    'stok_sebelum' => $stokSebelum,
                    'stok_sesudah' => $bahan->stok_akhir,
                    'tanggal' => $tanggal
                ]);

                // Insert history
                StokHistory::create([
                    'bahan_id' => $request->bahan_id,
                    'jenis' => 'out',
                    'jumlah' => $request->jumlah,
                    'keterangan' => $request->keterangan,
                    'user_name' => $request->user_name,
                    'tanggal' => $tanggal,
                ]);
            });

            return response()->json([
                'success' => true,
                'message' => 'Stok berhasil diambil'
            ], 200);
        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation error in stokOut', ['errors' => $e->errors()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Error in stokOut', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 400);
        }
    }
}
