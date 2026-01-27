# ===========================================
# FIX: PEGAWAI LICENSE ISSUE - BACKEND LARAVEL
# ===========================================

## 1. CEK STRUKTUR DATABASE
# Pastikan tabel 'toko' memiliki kolom 'license_token'
php artisan tinker
# Jalankan di tinker:
Schema::hasColumn('toko', 'license_token'); // harus return true

## 2. CEK MIGRATION TOKO
# Jika belum ada kolom license_token, buat migration:
php artisan make:migration add_license_token_to_toko_table --table=toko

# Isi migration file:
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('toko', function (Blueprint $table) {
            $table->text('license_token')->nullable()->after('telepon');
        });
    }

    public function down(): void
    {
        Schema::table('toko', function (Blueprint $table) {
            $table->dropColumn('license_token');
        });
    }
};

# Jalankan migration:
php artisan migrate

## 3. UPDATE MODEL TOKO
# Pastikan Model Toko.php memiliki fillable license_token:
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Toko extends Model
{
    use HasFactory;

    protected $fillable = [
        'nama_toko',
        'alamat',
        'telepon',
        'license_token',
        // ... other fields
    ];

    // Relasi dengan User
    public function users()
    {
        return $this->hasMany(User::class);
    }
}

## 4. UPDATE LOGIN CONTROLLER
# Modifikasi app/Http/Controllers/Auth/LoginController.php
# atau app/Http/Controllers/Api/Auth/LoginController.php

<?php

namespace App\Http\Controllers\Api\Auth;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Toko;

class LoginController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'username' => 'required|string',
            'password' => 'required|string',
        ]);

        $user = User::where('username', $request->username)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Username atau password salah'
            ], 401);
        }

        // Cek apakah user aktif
        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Akun tidak aktif'
            ], 401);
        }

        // Load data toko dengan license_token
        $toko = Toko::find($user->toko_id);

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
                    'license_token' => $licenseToken, // License dari toko untuk pegawai
                    'is_trial' => $user->is_trial,
                    'trial_expires_at' => $user->trial_expires_at,
                    'is_active' => $user->is_active,
                    'created_at' => $user->created_at,
                    'updated_at' => $user->updated_at,
                ],
                'toko' => [
                    'id' => $toko->id,
                    'nama_toko' => $toko->nama_toko,
                    'alamat' => $toko->alamat,
                    'telepon' => $toko->telepon,
                    'license_token' => $toko->license_token, // Pastikan dikirim
                ]
            ]
        ]);
    }
}

## 5. UPDATE TOKO CONTROLLER
# Pastikan update toko juga menyimpan license_token
# app/Http/Controllers/Api/TokoController.php

<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Toko;
use Illuminate\Support\Facades\Validator;

class TokoController extends Controller
{
    public function update(Request $request, $id)
    {
        $validator = Validator::make($request->all(), [
            'nama_toko' => 'required|string|max:255',
            'alamat' => 'required|string',
            'telepon' => 'required|string|max:20',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        $toko = Toko::find($id);

        if (!$toko) {
            return response()->json([
                'success' => false,
                'message' => 'Toko tidak ditemukan'
            ], 404);
        }

        // Update data toko
        $toko->update([
            'nama_toko' => $request->nama_toko,
            'alamat' => $request->alamat,
            'telepon' => $request->telepon,
        ]);

        // Jika ada license_token dari frontend, update juga
        if ($request->has('license_token')) {
            $toko->update(['license_token' => $request->license_token]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data toko berhasil diupdate',
            'data' => [
                'toko' => $toko
            ]
        ]);
    }
}

## 6. CEK DAN UPDATE DATA DI DATABASE
# Pastikan owner sudah memiliki license_token yang valid
php artisan tinker

# Jalankan di tinker untuk cek data:
$toko = App\Models\Toko::find(1); // Ganti dengan ID toko yang benar
echo "Toko license_token: " . $toko->license_token . "\n";

$users = App\Models\User::where('toko_id', 1)->get();
foreach($users as $user) {
    echo "User: {$user->username} ({$user->role}) - License: {$user->license_token}\n";
}

# Jika toko belum punya license_token, set manual:
$toko->license_token = 'your-valid-license-token-here';
$toko->save();

## 7. TEST LOGIN PEGAWAI
# Setelah semua perubahan, test login sebagai pegawai
# Response harus include data toko dengan license_token

echo "=== BACKEND FIXES COMPLETED ===";
echo "Sekarang user pegawai akan mendapatkan license_token dari toko";