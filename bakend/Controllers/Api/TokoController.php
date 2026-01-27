<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Toko;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Validator;

class TokoController extends Controller
{
    /**
     * Get all toko by owner_id
     */
    public function index(Request $request)
    {
        try {
            Log::info('=== GET TOKO LIST REQUEST ===');
            Log::info('Query params:', $request->all());

            $ownerId = $request->query('owner_id');

            if (!$ownerId) {
                return response()->json([
                    'success' => false,
                    'message' => 'owner_id required',
                ], 422);
            }

            Log::info('Searching toko with owner_id: ' . $ownerId);

            $tokoList = Toko::where('owner_id', $ownerId)
                ->orderBy('created_at', 'desc')
                ->get();

            // Fallback: If no toko found with owner_id, try to get toko from user's toko_id
            // This handles old data where owner_id might be NULL
            if ($tokoList->isEmpty()) {
                Log::info('No toko found with owner_id, trying fallback...');
                
                $user = \App\Models\User::find($ownerId);
                if ($user && $user->toko_id) {
                    $toko = Toko::find($user->toko_id);
                    if ($toko) {
                        // Update owner_id for this toko
                        $toko->update(['owner_id' => $ownerId]);
                        Log::info('Updated toko owner_id for toko_id: ' . $toko->id);
                        
                        $tokoList = collect([$toko]);
                    }
                }
            }

            Log::info('✅ Found ' . $tokoList->count() . ' toko');
            Log::info('Toko list data:', $tokoList->toArray());

            return response()->json([
                'success' => true,
                'message' => 'Toko list retrieved successfully',
                'data' => $tokoList,
            ], 200);

        } catch (\Exception $e) {
            Log::error('❌ Error get toko list: ' . $e->getMessage());
            Log::error($e->getTraceAsString());
            return response()->json([
                'success' => false,
                'message' => 'Server error: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Create new toko (cabang)
     */
    public function store(Request $request)
    {
        try {
            Log::info('=== CREATE TOKO REQUEST ===');
            Log::info('Request data:', $request->all());

            $validator = Validator::make($request->all(), [
                'nama_toko' => 'required|string|max:255',
                'alamat' => 'nullable|string',
                'telepon' => 'nullable|string|max:20',
                'owner_id' => 'required|integer|exists:users,id',
            ]);

            if ($validator->fails()) {
                Log::warning('Validation failed:', $validator->errors()->toArray());
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error',
                    'errors' => $validator->errors(),
                ], 422);
            }

            $toko = Toko::create([
                'nama_toko' => $request->nama_toko,
                'alamat' => $request->alamat,
                'telepon' => $request->telepon,
                'owner_id' => $request->owner_id,
                // Jika owner punya license_token yang aktif, salin ke toko baru
                'license_token' => (function () use ($request) {
                    try {
                        $owner = \App\Models\User::find($request->owner_id);
                        if ($owner && !empty($owner->license_token)) {
                            return $owner->license_token;
                        }
                    } catch (\Exception $e) {
                        // ignore and return null
                    }
                    return null;
                })(),
            ]);

            Log::info('✅ Toko created successfully with ID: ' . $toko->id);

            return response()->json([
                'success' => true,
                'message' => 'Cabang toko berhasil ditambahkan',
                'data' => $toko,
            ], 201);

        } catch (\Exception $e) {
            Log::error('❌ Error create toko: ' . $e->getMessage());
            Log::error($e->getTraceAsString());
            return response()->json([
                'success' => false,
                'message' => 'Server error: ' . $e->getMessage(),
            ], 500);
        }
    }

    public function show($id)
    {
        $toko = Toko::findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $toko
        ]);
    }

    public function update(Request $request, $id)
    {
        try {
            Log::info('=== UPDATE TOKO REQUEST ===');
            Log::info('Toko ID: ' . $id);
            Log::info('Request data:', $request->all());

            $toko = Toko::find($id);

            if (!$toko) {
                Log::warning('❌ Toko not found with ID: ' . $id);
                return response()->json([
                    'success' => false,
                    'message' => 'Toko tidak ditemukan',
                ], 404);
            }

            $validator = Validator::make($request->all(), [
                'nama_toko' => 'sometimes|required|string|max:255',
                'alamat' => 'nullable|string',
                'telepon' => 'nullable|string|max:20',
                'license_token' => 'nullable|string',
            ]);

            if ($validator->fails()) {
                Log::warning('Validation failed:', $validator->errors()->toArray());
                return response()->json([
                    'success' => false,
                    'message' => 'Validation error',
                    'errors' => $validator->errors(),
                ], 422);
            }

            // Update data toko
            $toko->update([
                'nama_toko' => $request->nama_toko ?? $toko->nama_toko,
                'alamat' => $request->alamat ?? $toko->alamat,
                'telepon' => $request->telepon ?? $toko->telepon,
            ]);

            // Jika ada license_token dari frontend, update juga
            if ($request->has('license_token')) {
                $toko->update(['license_token' => $request->license_token]);
            }

            Log::info('✅ Toko updated successfully');

            return response()->json([
                'success' => true,
                'message' => 'Toko berhasil diupdate',
                'data' => $toko
            ]);

        } catch (\Exception $e) {
            Log::error('❌ Error update toko: ' . $e->getMessage());
            Log::error($e->getTraceAsString());
            return response()->json([
                'success' => false,
                'message' => 'Server error: ' . $e->getMessage(),
            ], 500);
        }
    }

    /**
     * Delete toko (cabang)
     */
    public function destroy($id)
    {
        try {
            Log::info('=== DELETE TOKO REQUEST ===');
            Log::info('Toko ID: ' . $id);

            $toko = Toko::find($id);

            if (!$toko) {
                Log::warning('❌ Toko not found with ID: ' . $id);
                return response()->json([
                    'success' => false,
                    'message' => 'Toko tidak ditemukan',
                ], 404);
            }

            // Delete toko (cascade will delete related bahan and users if configured)
            $toko->delete();

            Log::info('✅ Toko deleted successfully');

            return response()->json([
                'success' => true,
                'message' => 'Cabang toko berhasil dihapus',
            ], 200);

        } catch (\Exception $e) {
            Log::error('❌ Error delete toko: ' . $e->getMessage());
            Log::error($e->getTraceAsString());
            return response()->json([
                'success' => false,
                'message' => 'Server error: ' . $e->getMessage(),
            ], 500);
        }
    }
}
