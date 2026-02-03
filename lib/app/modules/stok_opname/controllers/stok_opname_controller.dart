import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/widgets/snackbar.dart';
import 'package:stock_opname/app/utils/trial_helper.dart';
import 'package:stock_opname/app/services/trial_service.dart';
import '../models/bahan_model.dart';

class StokOpnameController extends GetxController {
  final GetStorage _store = GetStorage();
  RxList<Bahan> bahanList = <Bahan>[].obs;
  RxBool loading = false.obs;
  RxString error = ''.obs;

  // Toko name for AppBar (reactive)
  RxString tokoName = 'YB Stock Opname'.obs;

  // Loading states untuk setiap operasi
  RxBool isAddingBahan = false.obs;
  RxBool isEditingBahan = false.obs;
  RxBool isDeletingBahan = false.obs;
  RxBool isTambahStok = false.obs;
  RxBool isAmbilBahan = false.obs;
  RxBool isSubmittingOut = false.obs;

  // Debounce protection untuk submit
  Rx<DateTime?> lastSubmitTap = Rx<DateTime?>(null);

  // Selection map for OUT page (bahanId -> jumlah)
  final RxMap<int, int> outSelections = <int, int>{}.obs;

  // Search query for OUT page (Ambil Bahan)
  RxString outSearchQuery = ''.obs;

  // Search query for Dashboard (Daftar Bahan)
  RxString dashboardSearchQuery = ''.obs;

  // Status filter: 'semua', 'habis', 'hampir_habis', 'aman'
  RxString statusFilter = 'semua'.obs;

  // Filtered list for OUT page (Ambil Bahan)
  List<Bahan> get filteredOutList {
    var items = bahanList.toList();

    // Filter by search query (OUT page)
    if (outSearchQuery.value.isNotEmpty) {
      items = items.where((bahan) {
        return bahan.nama.toLowerCase().contains(
          outSearchQuery.value.toLowerCase(),
        );
      }).toList();
    }

    return items;
  }

  // Filtered list for Dashboard (Daftar Bahan)
  List<Bahan> get filteredBahanList {
    var items = bahanList.toList();

    // Filter by search query (Dashboard)
    if (dashboardSearchQuery.value.isNotEmpty) {
      items = items.where((bahan) {
        return bahan.nama.toLowerCase().contains(
          dashboardSearchQuery.value.toLowerCase(),
        );
      }).toList();
    }

    // Filter by status
    if (statusFilter.value != 'semua') {
      items = items.where((bahan) {
        final sisa = bahan.stokAkhir;
        switch (statusFilter.value) {
          case 'habis':
            return sisa <= 0;
          case 'hampir_habis':
            return sisa > 0 && sisa <= 5;
          case 'aman':
            return sisa > 5;
          default:
            return true;
        }
      }).toList();
    }

    return items;
  }

  @override
  void onInit() {
    super.onInit();
    // Setup trial data jika belum ada (untuk testing)
    TrialHelper.setupTrialDataForTesting();

    // Refresh toko/license data from server so UI reflects DB changes
    refreshTokoAndLicense()
        .then((_) => loadTokoName())
        .then((_) => fetchBahan())
        .catchError((e) {
          print('⚠️ refreshTokoAndLicense failed: $e');
          // fallback to regular flow
          loadTokoName();
          fetchBahan();
        });
  }

  // Load toko name from storage
  void loadTokoName() {
    try {
      final user = _store.read('saved_user');
      if (user != null && user is Map) {
        final toko = user['toko'];
        if (toko != null && toko is Map) {
          final namaToko = toko['nama_toko']?.toString() ?? '';
          // Update tokoName dengan nama toko dari storage
          if (namaToko.isNotEmpty) {
            tokoName.value = namaToko;
            print('✅ Toko name loaded: ${tokoName.value}');
          } else {
            tokoName.value = 'YB Stock Opname';
            print('⚠️ Toko name kosong, gunakan default');
          }
        }
      }
    } catch (e) {
      print('❌ Error loading toko name: $e');
    }
  }

  // Fetch bahan from backend
  Future<void> fetchBahan() async {
    loading.value = true;
    error.value = '';
    try {
      print('=== FETCH BAHAN START ===');

      // Get toko_id from storage for debugging
      final user = _store.read('saved_user');
      print('User data: $user');
      if (user != null && user is Map) {
        print('Toko ID: ${user['toko_id']}');
      } else {
        print('❌ User data tidak ditemukan atau format salah');
        error.value = 'User data tidak valid. Silakan login ulang.';
        loading.value = false;
        return;
      }

      final data = await ApiService.getBahan();
      print('✅ Received ${data.length} bahan from API');

      bahanList.value = data;

      if (data.isEmpty) {
        print(
          '⚠️ No bahan data from server - but this is OK, will show empty state',
        );
        // Don't set error here, let the empty state UI handle it
      } else {
        print('Sample bahan: ${data.first.nama}');
      }
    } on Exception catch (e) {
      print('❌ Exception fetching bahan: $e');

      // User-friendly error messages
      if (e.toString().contains('timeout') ||
          e.toString().contains('Failed host lookup')) {
        error.value =
            'Tidak dapat terhubung ke server.\nPastikan Internet tersedia.';
      } else if (e.toString().contains('SocketException')) {
        error.value =
            'Koneksi ke server gagal.\nPeriksa koneksi internet atau server.';
      } else {
        error.value = 'Gagal memuat data: ${e.toString()}';
      }
      bahanList.value = [];
    } catch (e, stackTrace) {
      print('❌ Error fetching bahan: $e');
      print('StackTrace: $stackTrace');
      error.value = 'Gagal memuat data bahan: $e';
      bahanList.value = [];
    } finally {
      loading.value = false;
      print('=== FETCH BAHAN END (loading: ${loading.value}) ===');
    }
  }

  // Get user name from storage
  String _getUserName() {
    try {
      final user = _store.read('saved_user');
      print('=== DEBUG USER DATA ===');
      print('User data: $user');
      print('User type: ${user.runtimeType}');

      if (user != null && user is Map) {
        print('User keys: ${user.keys}');
        print('Nama: ${user['nama']}');
        print('Username: ${user['username']}');
        return user['nama'] ?? user['username'] ?? 'System';
      }
    } catch (e) {
      print('Error getting user name: $e');
    }
    return 'System';
  }

  /// Fetch latest toko data from backend and update local saved_user
  Future<void> refreshTokoAndLicense() async {
    try {
      final saved = _store.read('saved_user');
      if (saved == null || saved is! Map) {
        print('❌ No saved_user found, skipping refreshTokoAndLicense');
        return;
      }

      int? tokoId;
      if (saved['toko'] != null && saved['toko'] is Map) {
        tokoId = saved['toko']['id'] as int? ?? saved['toko_id'] as int?;
      } else {
        tokoId = saved['toko_id'] as int?;
      }

      if (tokoId == null) {
        print('❌ toko_id not found in saved_user');
        return;
      }

      final freshToko = await ApiService.getTokoById(tokoId);
      if (freshToko != null) {
        print('✅ Fetched fresh toko: $freshToko');
        // Update saved_user toko object
        saved['toko'] = freshToko;
        // also ensure toko_id exists
        saved['toko_id'] = freshToko['id'];
        _store.write('saved_user', saved);

        // Reload TrialService to recalc license/trial state
        if (Get.isRegistered<TrialService>()) {
          Get.find<TrialService>().loadTrialStatus();
          print('✅ TrialService reloaded after toko refresh');
        }
      } else {
        print('⚠️ freshToko == null');
      }
    } catch (e, st) {
      print('❌ Error in refreshTokoAndLicense: $e');
      print(st);
      rethrow;
    }
  }

  // Tambah stok IN
  Future<bool> tambahStok(int bahanId, int jumlah, String? keterangan) async {
    if (isTambahStok.value) return false; // Prevent double click
    isTambahStok.value = true;

    try {
      // Ambil detail bahan untuk dialog
      final bahan = bahanList.firstWhereOrNull((b) => b.id == bahanId);

      final userName = _getUserName();
      final success = await ApiService.tambahStok(
        bahanId,
        jumlah,
        keterangan,
        userName,
      );
      if (success) {
        await fetchBahan();

        // Tampilkan dialog sukses dengan rincian
        if (bahan != null) {
          _showSuccessDialogIn(
            nama: bahan.nama,
            jumlah: jumlah,
            satuan: bahan.satuan,
            keterangan: keterangan,
          );
        }
        return true;
      } else {
        SnackbarHelper.errorTop('Gagal', 'Tidak bisa menyimpan stok masuk');
        return false;
      }
    } on Exception catch (e) {
      // Handle timeout and other exceptions
      String errorMsg = e.toString();
      if (errorMsg.contains('Waktu permintaan habis')) {
        SnackbarHelper.errorTop(
          'Timeout',
          'Koneksi lambat atau terputus. Silakan coba lagi.',
        );
      } else if (errorMsg.contains('SocketException') ||
          errorMsg.contains('Failed host lookup')) {
        SnackbarHelper.errorTop(
          'Tidak Ada Koneksi',
          'Periksa koneksi internet Anda dan coba lagi.',
        );
      } else {
        SnackbarHelper.errorTop('Gagal', 'Tidak bisa menyimpan stok masuk');
      }
      return false;
    } catch (e) {
      SnackbarHelper.errorTop('Error', 'Terjadi kesalahan: ${e.toString()}');
      return false;
    } finally {
      isTambahStok.value = false;
    }
  }

  void _showSuccessDialogIn({
    required String nama,
    required int jumlah,
    required String satuan,
    String? keterangan,
  }) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Colors.white, Color(0xFFE8F5FF)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 50,
                  color: Colors.blue.shade600,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                'Stok Berhasil Ditambahkan!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Data stok masuk telah tersimpan',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Rincian Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 18,
                      color: Colors.blue.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rincian Penambahan Stok',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Item Detail
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.add_box_rounded,
                        color: Colors.blue.shade600,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nama,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Jumlah ditambahkan',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$jumlah $satuan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Keterangan (jika ada)
              if (keterangan != null && keterangan.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.orange.shade200, width: 1),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.notes,
                        size: 18,
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keterangan',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange.shade700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              keterangan,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  // Ambil stok OUT
  Future<void> ambilBahan(int bahanId, int jumlah) async {
    if (isAmbilBahan.value) return; // Prevent double click

    final bahan = bahanList.firstWhereOrNull((b) => b.id == bahanId);
    if (bahan == null) {
      SnackbarHelper.errorTop('Error', 'Bahan tidak ditemukan');
      return;
    }

    if (bahan.stokOutHariIni + jumlah > bahan.batasHarian) {
      SnackbarHelper.infoTop(
        'Batas Harian Terlampaui',
        'Maks ${bahan.batasHarian} per hari',
      );
      return;
    }

    isAmbilBahan.value = true;
    try {
      final userName = _getUserName();
      final result = await ApiService.ambilBahan(
        bahanId,
        jumlah,
        userName,
        null,
      );
      if (result['success'] == true) {
        await fetchBahan();
        SnackbarHelper.successTop('Tersimpan', 'Pengambilan bahan disimpan');
      } else {
        // Tampilkan pesan error dari backend dengan jelas
        final errorMessage = result['message'] ?? 'Gagal menyimpan pengambilan bahan';
        print('❌ Ambil bahan gagal: $errorMessage');
        SnackbarHelper.errorTop('Gagal Menyimpan', errorMessage);
      }
    } catch (e) {
      // Catch exception yang tidak tertangani di ApiService
      String errorMsg = 'Terjadi kesalahan: ${e.toString()}';

      // Berikan pesan yang lebih jelas
      if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
        errorMsg = 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      } else if (e.toString().contains('timeout')) {
        errorMsg = 'Koneksi timeout. Internet terlalu lambat. Silakan coba lagi.';
      }

      print('❌ Exception ambilBahan: $e');
      SnackbarHelper.errorTop('Gagal Menyimpan', errorMsg);
    } finally {
      isAmbilBahan.value = false;
    }
  }

  // Helpers for OUT page selections
  void incrementOut(int bahanId) {
    final current = outSelections[bahanId] ?? 0;
    outSelections[bahanId] = current + 1;
    outSelections.refresh(); // Force reactive update
  }

  void decrementOut(int bahanId) {
    final current = outSelections[bahanId] ?? 0;
    final next = current - 1;
    if (next <= 0) {
      outSelections.remove(bahanId);
    } else {
      outSelections[bahanId] = next;
    }
    outSelections.refresh(); // Force reactive update
  }

  void setOutSelection(int bahanId, int value) {
    if (value <= 0) {
      outSelections.remove(bahanId);
    } else {
      outSelections[bahanId] = value;
    }
    outSelections.refresh(); // Force reactive update
  }

  Future<void> submitOutSelections() async {
    if (isSubmittingOut.value) return; // Prevent double click

    // Validate per item against batas harian
    for (final entry in outSelections.entries) {
      final bahan = bahanList.firstWhereOrNull((b) => b.id == entry.key);
      if (bahan == null) continue;
      final jumlah = entry.value;
      if (bahan.stokOutHariIni + jumlah > bahan.batasHarian) {
        SnackbarHelper.infoTop(
          'Batas Harian Terlampaui',
          'Pengambilan ${bahan.nama} melebihi batas harian (maks ${bahan.batasHarian})!',
        );
        return;
      }
    }

    isSubmittingOut.value = true;
    try {
      // Simpan detail untuk dialog
      final itemDetails = <Map<String, dynamic>>[];
      for (final entry in outSelections.entries) {
        final bahan = bahanList.firstWhereOrNull((b) => b.id == entry.key);
        if (bahan != null) {
          itemDetails.add({
            'nama': bahan.nama,
            'jumlah': entry.value,
            'satuan': bahan.satuan,
          });
        }
      }

      // Submit
      final userName = _getUserName();
      bool allSuccess = true;
      String? firstErrorMessage;
      for (final entry in outSelections.entries) {
        try {
          final result = await ApiService.ambilBahan(
            entry.key,
            entry.value,
            userName,
            null,
          );
          if (result['success'] != true) {
            allSuccess = false;
            // Simpan pesan error pertama dari backend
            firstErrorMessage ??= result['message'];
            break; // Stop on first error
          }
        } on Exception catch (e) {
          // Exception sudah ditangani di ApiService, tinggal ambil pesannya
          String errorMsg = e.toString();

          // Berikan pesan yang lebih jelas untuk user
          if (errorMsg.contains('timeout') || errorMsg.contains('TimeoutException')) {
            firstErrorMessage ??= 'Koneksi timeout (50 detik). Internet terlalu lambat. Silakan coba lagi saat koneksi lebih baik.';
          } else if (errorMsg.contains('SocketException') || errorMsg.contains('Failed host lookup')) {
            firstErrorMessage ??= 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
          } else if (errorMsg.contains('HandshakeException') || errorMsg.contains('CERTIFICATE_VERIFY_FAILED')) {
            firstErrorMessage ??= 'Masalah keamanan koneksi SSL. Hubungi administrator jika masalah berlanjut.';
          } else if (errorMsg.contains('NetworkInterface') || errorMsg.contains('no address')) {
            firstErrorMessage ??= 'Tidak ada koneksi internet. Pastikan WiFi/Data aktif.';
          } else {
            firstErrorMessage ??= errorMsg;
          }

          allSuccess = false;
          break; // Stop on error
        } catch (e) {
          // Catch error generik yang tidak ter-cover
          firstErrorMessage ??= 'Terjadi kesalahan tak terduga: ${e.toString()}';
          allSuccess = false;
          break;
        }
      }

      if (allSuccess) {
        outSelections.clear();
        await fetchBahan();

        // Tampilkan dialog sukses dengan rincian
        _showSuccessDialog(itemDetails);
      } else {
        // Tampilkan pesan error yang sudah jelas
        final displayError = firstErrorMessage ?? 'Gagal menyimpan pengambilan bahan. Silakan coba lagi.';
        print('❌ Submit out gagal: $displayError');
        SnackbarHelper.errorTop('Gagal Menyimpan', displayError);
      }
    } finally {
      isSubmittingOut.value = false;
    }
  }

  void _showSuccessDialog(List<Map<String, dynamic>> itemDetails) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Colors.white, Color(0xFFF0FFF4)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 50,
                  color: Colors.green.shade600,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                'Pengambilan Berhasil!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Data pengambilan bahan telah tersimpan',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Rincian Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 18,
                      color: Colors.green.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rincian Pengambilan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.green.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // List Items
              Container(
                constraints: const BoxConstraints(maxHeight: 250),
                child: SingleChildScrollView(
                  child: Column(
                    children: itemDetails.map((item) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.inventory_2,
                                color: Colors.blue.shade600,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['nama'],
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Jumlah diambil',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${item['jumlah']} ${item['satuan']}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Summary
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade400, Colors.green.shade600],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Item',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${itemDetails.length} Item',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: true,
    );
  }

  // Summary of today stock
  ({int totalSku, int habis, int hampirHabis, int aman}) get todaySummary {
    final totalSku = bahanList.length;
    int habis = 0, hampirHabis = 0, aman = 0;
    for (final b in bahanList) {
      final sisa = b.stokAkhir;
      if (sisa <= 0) {
        habis++;
      } else if (sisa <= 5) {
        hampirHabis++;
      } else {
        aman++;
      }
    }
    return (
      totalSku: totalSku,
      habis: habis,
      hampirHabis: hampirHabis,
      aman: aman,
    );
  }

  // Tambah bahan baru
  Future<void> addBahan({
    required String nama,
    required String satuan,
    required int stokAwal,
    required int batasHarian,
    int jedaHari = 0,
  }) async {
    if (isAddingBahan.value) return; // Prevent double click
    isAddingBahan.value = true;

    try {
      final success = await ApiService.addBahan(
        nama: nama,
        satuan: satuan,
        stokAwal: stokAwal,
        batasHarian: batasHarian,
        jedaHari: jedaHari,
      );

      if (success) {
        await fetchBahan();
        Get.back(); // Close the add dialog/page
        SnackbarHelper.successTop(
          'Berhasil',
          'Bahan baru berhasil ditambahkan',
        );
      } else {
        SnackbarHelper.errorTop('Gagal', 'Tidak bisa menambahkan bahan baru');
      }
    } finally {
      isAddingBahan.value = false;
    }
  }

  // Edit bahan
  Future<void> editBahan({
    required int id,
    required String nama,
    required String satuan,
    int? stokAwal, // Nullable untuk menandai optional
    required int batasHarian,
    int jedaHari = 0,
  }) async {
    if (isEditingBahan.value) return; // Prevent double click
    isEditingBahan.value = true;

    try {
      print('=== EDIT BAHAN START ===');
      print(
        'ID: $id, Nama: $nama, Satuan: $satuan, StokAwal: $stokAwal, BatasHarian: $batasHarian, JedaHari: $jedaHari',
      );

      final success = await ApiService.editBahan(
        id: id,
        nama: nama,
        satuan: satuan,
        stokAwal: stokAwal, // Bisa null
        batasHarian: batasHarian,
        jedaHari: jedaHari,
      );

      if (success) {
        await fetchBahan();
        Get.back();
        SnackbarHelper.successTop('Berhasil', 'Bahan berhasil diupdate');
      } else {
        SnackbarHelper.errorTop(
          'Gagal',
          'Tidak bisa mengupdate bahan. Periksa log untuk detail error.',
        );
      }
    } catch (e) {
      print('❌ Error in editBahan controller: $e');
      SnackbarHelper.errorTop('Error', 'Terjadi kesalahan: ${e.toString()}');
    } finally {
      isEditingBahan.value = false;
      print('=== EDIT BAHAN END ===');
    }
  }

  // Hapus bahan
  Future<void> deleteBahan(int id) async {
    if (isDeletingBahan.value) return; // Prevent double click

    final bahan = bahanList.firstWhereOrNull((b) => b.id == id);
    if (bahan == null) return;

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Konfirmasi Hapus'),
        content: Text('Apakah Anda yakin ingin menghapus "${bahan.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    isDeletingBahan.value = true;
    try {
      final success = await ApiService.deleteBahan(id);
      if (success) {
        await fetchBahan();
        SnackbarHelper.successTop(
          'Berhasil',
          'Bahan "${bahan.nama}" berhasil dihapus',
        );
      } else {
        SnackbarHelper.errorTop(
          'Gagal',
          'Tidak bisa menghapus bahan. Mungkin bahan sudah memiliki riwayat Opname.',
        );
      }
    } finally {
      isDeletingBahan.value = false;
    }
  }
}
