<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class UserController extends Controller
{
    public function index(Request $request)
    {
        $request->validate([
            'toko_id' => 'required|integer|exists:toko,id'
        ]);

        $users = User::with('toko:id,nama_toko')
            ->where('toko_id', $request->toko_id)
            ->select(['id', 'username', 'nama', 'role', 'is_active', 'created_at', 'toko_id'])
            ->orderBy('role')
            ->orderBy('nama')
            ->get()
            ->map(function ($user) {
                return [
                    'id' => $user->id,
                    'username' => $user->username,
                    'nama' => $user->nama,
                    'role' => $user->role,
                    'is_active' => (bool)$user->is_active,
                    'created_at' => $user->created_at->toIso8601String(),
                    'nama_toko' => $user->toko->nama_toko ?? null,
                ];
            });

        return response()->json([
            'success' => true,
            'data' => $users
        ]);
    }

    public function store(Request $request)
    {
        $request->validate([
            'toko_id' => 'required|integer|exists:toko,id',
            'username' => 'required|string|unique:users,username|max:255',
            'nama' => 'required|string|max:255',
            'password' => 'required|string|min:6',
            'role' => 'required|in:admin,pegawai',
        ]);

        User::create([
            'toko_id' => $request->toko_id,
            'username' => $request->username,
            'nama' => $request->nama,
            'password' => Hash::make($request->password),
            'role' => $request->role,
            'is_active' => true,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'User berhasil dibuat'
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $request->validate([
            'nama' => 'nullable|string|max:255',
            'role' => 'nullable|in:admin,pegawai',
            'is_active' => 'nullable|boolean',
            'password' => 'nullable|string|min:6',
        ]);

        $user = User::findOrFail($id);
        
        if ($request->has('nama')) {
            $user->nama = $request->nama;
        }
        
        if ($request->has('role')) {
            $user->role = $request->role;
        }
        
        if ($request->has('is_active')) {
            $user->is_active = $request->is_active;
        }
        
        if ($request->filled('password')) {
            $user->password = Hash::make($request->password);
        }
        
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'User berhasil diupdate'
        ]);
    }

    public function destroy($id)
    {
        $user = User::findOrFail($id);
        $user->delete();

        return response()->json([
            'success' => true,
            'message' => 'User berhasil dihapus'
        ]);
    }

    /**
     * Get current user & toko data (refresh)
     * Accepts query param `user_id` and returns fresh user+toko info
     */
    public function me(Request $request)
    {
        $request->validate([
            'user_id' => 'required|integer|exists:users,id'
        ]);

        $user = User::with('toko')->find($request->user_id);

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User tidak ditemukan'
            ], 404);
        }

        $toko = $user->toko;

        $licenseToken = null;
        if ($user->role === 'owner' && $user->license_token) {
            $licenseToken = $user->license_token;
        } elseif ($user->role !== 'owner' && $toko && $toko->license_token) {
            $licenseToken = $toko->license_token;
        }

        return response()->json([
            'success' => true,
            'message' => 'User data retrieved',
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
                'toko' => $toko ? [
                    'id' => $toko->id,
                    'nama_toko' => $toko->nama_toko,
                    'alamat' => $toko->alamat,
                    'telepon' => $toko->telepon,
                    'license_token' => $toko->license_token,
                ] : null,
            ]
        ]);
    }
}
