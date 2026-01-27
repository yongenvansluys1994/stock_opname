import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/widgets/snackbar.dart';
import 'package:stock_opname/app/modules/stok_opname/controllers/stok_opname_controller.dart';
import 'package:stock_opname/app/routes/app_pages.dart';

class SettingsController extends GetxController {
  final GetStorage _storage = GetStorage();

  // User data
  RxString userName = ''.obs;
  RxString userRole = ''.obs;
  RxInt tokoId = 0.obs;

  // Toko data
  final TextEditingController namaTokoController = TextEditingController();
  final TextEditingController alamatController = TextEditingController();
  final TextEditingController teleponController = TextEditingController();

  RxBool isLoadingToko = false.obs;
  RxBool isSavingToko = false.obs;

  // Theme
  RxBool isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _loadThemePreference();
    if (tokoId.value > 0) {
      loadTokoData();
    }
  }

  void _loadUserData() {
    final user = _storage.read('saved_user');
    if (user != null && user is Map) {
      userName.value = user['name'] ?? user['username'] ?? '';
      userRole.value = user['role'] ?? 'pegawai';
      tokoId.value = user['toko_id'] ?? 0;

      // Load toko data dari cache dulu
      if (user['toko'] != null && user['toko'] is Map) {
        final toko = user['toko'] as Map;
        namaTokoController.text = toko['nama_toko'] ?? '';
        alamatController.text = toko['alamat'] ?? '';
        teleponController.text = toko['telepon'] ?? '';
      }

      print('User loaded: $userName, role: $userRole, tokoId: $tokoId');
    }
  }

  void _loadThemePreference() {
    final savedTheme = _storage.read('isDarkMode');
    isDarkMode.value = savedTheme ?? false;
  }

  Future<void> loadTokoData() async {
    if (tokoId.value == 0) return;

    isLoadingToko.value = true;
    try {
      final result = await ApiService.getToko(tokoId.value);

      if (result['success'] == true && result['data'] != null) {
        final toko = result['data']['toko'];
        namaTokoController.text = toko['nama_toko'] ?? '';
        alamatController.text = toko['alamat'] ?? '';
        teleponController.text = toko['telepon'] ?? '';
      }
    } catch (e) {
      print('Error loading toko: $e');
    } finally {
      isLoadingToko.value = false;
    }
  }

  Future<void> saveTokoData() async {
    if (tokoId.value == 0) {
      SnackbarHelper.errorTop('Error', 'Toko ID tidak ditemukan');
      return;
    }

    final namaToko = namaTokoController.text.trim();
    if (namaToko.isEmpty) {
      SnackbarHelper.errorTop('Error', 'Nama toko tidak boleh kosong');
      return;
    }

    isSavingToko.value = true;
    try {
      final result = await ApiService.updateToko(
        id: tokoId.value,
        namaToko: namaToko,
        alamat: alamatController.text.trim(),
        telepon: teleponController.text.trim(),
      );

      if (result['success'] == true) {
        // Update local storage
        final user = _storage.read('saved_user');
        if (user != null && user is Map) {
          // Check if result has data before accessing toko
          if (result['data'] != null && result['data']['toko'] != null) {
            user['toko'] = result['data']['toko'];
          } else {
            // Fallback: update toko manually from input
            user['toko'] = {
              'id': tokoId.value,
              'nama_toko': namaToko,
              'alamat': alamatController.text.trim(),
              'telepon': teleponController.text.trim(),
            };
          }
          await _storage.write('saved_user', user);
          print('✅ Toko data updated in storage');
        }

        SnackbarHelper.successTop('Berhasil', 'Data toko berhasil diupdate');

        // Navigate to stok opname and refresh data
        Get.offAllNamed(Routes.STOK_OPNAME);

        // Refresh toko name after navigation
        if (Get.isRegistered<StokOpnameController>()) {
          Get.find<StokOpnameController>().loadTokoName();
        }
      } else {
        SnackbarHelper.errorTop(
          'Gagal',
          result['message'] ?? 'Gagal update toko',
        );
      }
    } catch (e, stackTrace) {
      print('Error saving toko: $e');
      print('Stack trace: $stackTrace');
      SnackbarHelper.errorTop('Error', 'Tidak dapat terhubung ke server');
    } finally {
      isSavingToko.value = false;
    }
  }

  void toggleTheme() {
    // Toggle value
    final newValue = !isDarkMode.value;

    // Show confirmation dialog
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(newValue ? Icons.dark_mode : Icons.light_mode),
            SizedBox(width: 8),
            Text(newValue ? 'Dark Mode' : 'Light Mode'),
          ],
        ),
        content: Text(
          'Aplikasi akan dimuat ulang untuk menerapkan tema baru.',
          style: TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();

              // Apply theme
              isDarkMode.value = newValue;
              _storage.write('isDarkMode', newValue);
              Get.changeThemeMode(newValue ? ThemeMode.dark : ThemeMode.light);

              // Reload app
              Get.offAllNamed('/stok-opname');

              SnackbarHelper.successTop(
                'Theme',
                newValue ? 'Dark mode aktif' : 'Light mode aktif',
              );
            },
            child: Text('Terapkan'),
          ),
        ],
      ),
    );
  }

  // Refresh all controllers that use toko data
  void _refreshAllControllers() {
    try {
      // Import controller jika perlu
      // Trigger update semua observable yang terhubung dengan data toko
      final user = _storage.read('saved_user');

      if (user != null && user is Map) {
        // Update userName yang ditampilkan di settings jika perlu
        if (user['toko'] != null && user['toko'] is Map) {
          final toko = user['toko'] as Map;

          // Reload data di current controller
          namaTokoController.text = toko['nama_toko'] ?? '';
          alamatController.text = toko['alamat'] ?? '';
          teleponController.text = toko['telepon'] ?? '';

          print('✅ Settings page data refreshed');
        }

        // Update tokoName di StokOpnameController jika sudah registered
        try {
          if (Get.isRegistered<StokOpnameController>()) {
            final stokOpnameController = Get.find<StokOpnameController>();
            stokOpnameController.loadTokoName();
            print('✅ StokOpnameController tokoName refreshed');
          }
        } catch (e) {
          print('StokOpnameController not registered yet: $e');
        }
      }

      // Trigger reactive update dengan mengubah nilai observables
      // Ini akan memicu rebuild di semua widget yang observe data ini
      update();
    } catch (e) {
      print('Error refreshing controllers: $e');
    }
  }

  bool get isOwner => userRole.value == 'owner';

  @override
  void onClose() {
    namaTokoController.dispose();
    alamatController.dispose();
    teleponController.dispose();
    super.onClose();
  }
}
