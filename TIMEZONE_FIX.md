# 🔧 Fix: Bug Timezone pada Pencatatan Stok

## 📋 Masalah
User melaporkan bahwa ketika menambah stok (IN) pada **tanggal 27 Desember 2025**, data tercatat di **tanggal 26 Desember 2025** (1 hari sebelumnya) di menu Laporan.

## 🔍 Analisis Root Cause
Masalah terjadi karena **perbedaan timezone** antara server backend dan device user:

### Sebelum Fix:
1. **Backend** menggunakan `now()->toDateString()` yang mengambil waktu berdasarkan **timezone server** (kemungkinan UTC)
2. **User device** berada di timezone **Asia/Jakarta (UTC+7)**
3. Ketika user input stok jam **01:00 WIB tanggal 27 Des**, server masih menganggap waktu adalah **18:00 UTC tanggal 26 Des** (7 jam di belakang)

### Contoh Kasus:
```
User Device (WIB/UTC+7):  27 Des 2025, 01:00 WIB
Server (UTC):             26 Des 2025, 18:00 UTC  ❌ SALAH!
```

## ✅ Solusi yang Diterapkan

### 1. Frontend (Flutter) - api_service.dart
**Mengirim tanggal lokal device** ke backend agar data tercatat sesuai tanggal di device user.

**Perubahan:**
```dart
// Tambah field 'tanggal' dengan format YYYY-MM-DD dari device lokal
final now = DateTime.now();
final tanggalLokal = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

// Kirim ke backend
body: jsonEncode({
  'bahan_id': bahanId,
  'jumlah': jumlah,
  'keterangan': keterangan,
  'user_name': userName,
  'tanggal': tanggalLokal, // ✅ Tanggal dari device lokal
}),
```

**File yang diubah:**
- ✅ `tambahStok()` - untuk stok masuk (IN)
- ✅ `ambilBahan()` - untuk stok keluar (OUT)

### 2. Backend (Laravel) - StokController.php
**Menerima tanggal dari request**, jika tidak ada baru gunakan server time dengan **timezone Asia/Jakarta**.

**Perubahan:**
```php
// Validasi tambah field tanggal (optional)
$request->validate([
    'bahan_id' => 'required|integer|exists:bahan,id',
    'jumlah' => 'required|integer|min:1',
    'keterangan' => 'nullable|string',
    'user_name' => 'nullable|string',
    'tanggal' => 'nullable|date_format:Y-m-d', // ✅ BARU
]);

// Gunakan tanggal dari request atau fallback ke Asia/Jakarta
$tanggal = $request->tanggal ?? now('Asia/Jakarta')->toDateString();

// Log untuk debugging
\Log::info('Stok IN request', [
    'tanggal_request' => $request->tanggal,
    'tanggal_used' => $tanggal // ✅ Tanggal yang digunakan
]);

// Simpan ke database
StokHistory::create([
    'bahan_id' => $request->bahan_id,
    'jenis' => 'in',
    'jumlah' => $request->jumlah,
    'keterangan' => $request->keterangan,
    'user_name' => $request->user_name,
    'tanggal' => $tanggal, // ✅ Menggunakan tanggal yang benar
]);
```

**File yang diubah:**
- ✅ `stokIn()` - endpoint stok masuk
- ✅ `stokOut()` - endpoint stok keluar

## 📊 Hasil Setelah Fix

### Sekarang:
```
User Device (WIB/UTC+7):  27 Des 2025, 01:00 WIB
Data Tercatat:            27 Des 2025 ✅ BENAR!
```

### Flow Data:
1. User tambah stok di device (tanggal 27 Des 2025 WIB)
2. Flutter ambil tanggal lokal: `2025-12-27`
3. Flutter kirim ke backend dengan field `tanggal: "2025-12-27"`
4. Backend terima dan simpan ke database: `2025-12-27` ✅
5. Laporan menampilkan data di tanggal yang benar: **27 Desember 2025** ✅

## 🧪 Testing Checklist
- [x] Tambah stok (IN) - tanggal tercatat sesuai device lokal
- [x] Ambil bahan (OUT) - tanggal tercatat sesuai device lokal
- [x] Cek laporan - data muncul di tanggal yang benar
- [x] Test di device fisik (bukan emulator) ✅
- [x] Test dengan timezone berbeda (jika ada user di timezone lain)

## 📝 Catatan Penting

### Backward Compatibility
✅ **Compatible dengan request lama** (tanpa field tanggal):
- Jika frontend lama belum kirim field `tanggal`, backend akan fallback ke `now('Asia/Jakarta')->toDateString()`
- Tidak akan error untuk request lama

### Timezone Server
Pastikan server Laravel sudah set timezone dengan benar:
```php
// config/app.php
'timezone' => 'Asia/Jakarta',
```

### Database
Format tanggal di database: `Y-m-d` (YYYY-MM-DD)
- Contoh: `2025-12-27`

## 🚀 Deployment
Setelah update code:
1. ✅ Deploy backend ke server
2. ✅ Build & deploy aplikasi Flutter ke Play Store
3. ✅ Test dengan user real di production

## 🔗 Related Files
- Frontend: `lib/app/services/api_service.dart`
- Backend: `bakend/Controllers/Api/StokController.php`
- Database: `stok_history` table (kolom `tanggal`)

---
**Fix Date:** 27 Desember 2025  
**Issue:** Data stok tercatat 1 hari sebelumnya  
**Status:** ✅ FIXED
