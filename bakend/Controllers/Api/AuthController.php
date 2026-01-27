<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Toko;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\DB;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'username' => 'required|string',
            'password' => 'required|string',
        ]);

        $user = User::with('toko')
            ->where('username', $request->username)
            ->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Username atau password salah'
            ], 401);
        }

        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Anda tidak aktif. Hubungi admin.'
            ], 403);
        }

        // Load data toko
        $toko = $user->toko;

        if (!$toko) {
            return response()->json([
                'success' => false,
                'message' => 'Data toko tidak ditemukan'
            ], 404);
        }

        // Untuk pegawai, gunakan license_token dari toko
        // Untuk owner, gunakan license_token dari user (jika ada)
        $licenseToken = null;
        if ($user->role === 'owner' && $user->license_token) {
            $licenseToken = $user->license_token;
        } elseif ($user->role !== 'owner' && $toko->license_token) {
            $licenseToken = $toko->license_token;
        }

        return response()->json([
            'success' => true,
            'message' => 'Login berhasil',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'username' => $user->username,
                    'nama' => $user->nama,
                    'role' => $user->role,
                    'toko_id' => $user->toko_id,
                    'is_trial' => $user->is_trial,
                    'trial_expires_at' => $user->trial_expires_at,
                    'license_token' => $licenseToken,
                    'is_active' => $user->is_active,
                    'created_at' => $user->created_at,
                    'updated_at' => $user->updated_at,
                ],
                'toko' => [
                    'id' => $toko->id,
                    'nama_toko' => $toko->nama_toko,
                    'alamat' => $toko->alamat,
                    'telepon' => $toko->telepon,
                    'license_token' => $toko->license_token,
                ]
            ]
        ]);
    }

    public function register(Request $request)
    {
        // Validate request
        $validator = Validator::make($request->all(), [
            'username' => 'required|string|min:3|max:50|unique:users,username',
            'password' => 'required|string|min:6',
            'nama' => 'required|string|max:100',
            'nama_toko' => 'required|string|max:100',
            'alamat_toko' => 'nullable|string|max:255',
            'telepon_toko' => 'nullable|string|max:20',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors(),
            ], 422);
        }

        // Use database transaction to ensure atomicity
        DB::beginTransaction();
        
        try {
            // 1. Create Toko first
            $toko = Toko::create([
                'nama_toko' => $request->nama_toko,
                'alamat' => $request->alamat_toko ?? '',
                'telepon' => $request->telepon_toko ?? '',
                // owner_id will be updated after user creation
            ]);

            // 2. Create User as Owner with 2-day trial
            $trialExpiresAt = now()->addDays(2);
            
            $user = User::create([
                'toko_id' => $toko->id,
                'username' => $request->username,
                'password' => Hash::make($request->password),
                'nama' => $request->nama,
                'role' => 'owner',
                'is_active' => true,
                'is_trial' => true,
                'trial_expires_at' => $trialExpiresAt,
                'license_token' => null,
                'license_key' => null,
            ]);

            // 3. Update toko's owner_id
            $toko->update(['owner_id' => $user->id]);

            // Commit transaction
            DB::commit();

            // 4. Load toko relationship for response
            $user->load('toko');

            // 5. Return success response
            return response()->json([
                'success' => true,
                'message' => 'Registrasi berhasil! Silakan login.',
                'data' => [
                    'user' => [
                        'id' => $user->id,
                        'toko_id' => $user->toko_id,
                        'username' => $user->username,
                        'nama' => $user->nama,
                        'role' => $user->role,
                        'is_active' => (bool) $user->is_active,
                        'is_trial' => (bool) $user->is_trial,
                        'trial_expires_at' => $user->trial_expires_at?->toIso8601String(),
                        'toko' => [
                            'id' => $toko->id,
                            'nama_toko' => $toko->nama_toko,
                            'alamat' => $toko->alamat,
                            'telepon' => $toko->telepon,
                        ],
                    ],
                ],
            ], 201);

        } catch (\Exception $e) {
            // Rollback transaction on error
            DB::rollBack();
            
            \Log::error('Registration failed: ' . $e->getMessage());
            
            return response()->json([
                'success' => false,
                'message' => 'Registrasi gagal. Silakan coba lagi.',
                'error' => config('app.debug') ? $e->getMessage() : 'Internal server error',
            ], 500);
        }
    }
}
