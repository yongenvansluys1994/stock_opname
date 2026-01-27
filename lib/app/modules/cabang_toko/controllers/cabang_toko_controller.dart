import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/widgets/snackbar.dart';

class CabangTokoController extends GetxController {
  @override
  void onReady() {
    super.onReady();
    // Selalu refresh data cabang dan toko aktif saat halaman muncul
    _loadCurrentToko();
    fetchCabangList();
  }

  final storage = GetStorage();

  // Observable lists and states
  final cabangList = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final error = ''.obs;

  // Current toko info
  final currentTokoId = 0.obs;
  final currentTokoName = ''.obs;

  // Form controllers for add/edit cabang
  final namaTokoController = TextEditingController();
  final alamatController = TextEditingController();
  final teleponController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadCurrentToko();
    fetchCabangList();
  }

  @override
  void onClose() {
    namaTokoController.dispose();
    alamatController.dispose();
    teleponController.dispose();
    super.onClose();
  }

  void _loadCurrentToko() {
    final user = storage.read('saved_user');
    if (user != null && user is Map) {
      final toko = user['toko'];
      if (toko != null && toko is Map) {
        currentTokoId.value = toko['id'] ?? 0;
        currentTokoName.value = toko['nama_toko'] ?? '';
      }
    }
  }

  Future<void> fetchCabangList() async {
    try {
      isLoading.value = true;
      error.value = '';

      final user = storage.read('saved_user');
      if (user == null || user is! Map) {
        throw Exception('User tidak ditemukan');
      }

      final ownerId = user['id'];
      print('=== DEBUG fetchCabangList ===');
      print('Owner ID: $ownerId');
      print('User data: $user');

      // Call API to get all toko by owner_id
      final response = await ApiService.getCabangToko(ownerId);

      print('API Response: $response');

      if (response['success'] == true) {
        final data = response['data'] as List;
        print('Cabang data received: $data');
        print('Cabang count: ${data.length}');
        cabangList.value = data.map((e) => e as Map<String, dynamic>).toList();
      } else {
        error.value = response['message'] ?? 'Gagal mengambil data cabang';
      }
    } catch (e) {
      error.value = 'Error: ${e.toString()}';
      print('Error fetching cabang: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> switchCabang(int tokoId) async {
    try {
      // Update current toko_id in user session
      final user = storage.read('saved_user');
      if (user != null && user is Map) {
        // Find the selected toko from cabangList
        final selectedToko = cabangList.firstWhere(
          (toko) => toko['id'] == tokoId,
          orElse: () => {},
        );

        if (selectedToko.isNotEmpty) {
          user['toko'] = selectedToko;
          user['toko_id'] = tokoId;
          storage.write('saved_user', user);

          currentTokoId.value = tokoId;
          currentTokoName.value = selectedToko['nama_toko'] ?? '';

          // Refresh data - navigate to home and force refresh
          Get.back(); // Close current page

          // Navigate to home page to reload all data with new toko_id, kirim pesan sukses
          Get.offAllNamed(
            '/stok-opname',
            arguments: {
              'switchCabangSuccess': true,
              'message': 'Pindah ke cabang: ${selectedToko['nama_toko']}',
            },
          );
        }
      }
    } catch (e) {
      SnackbarHelper.infoTop('Error', 'Gagal pindah cabang: ${e.toString()}');
    }
  }

  Future<void> tambahCabang() async {
    try {
      final namaToko = namaTokoController.text.trim();
      final alamat = alamatController.text.trim();
      final telepon = teleponController.text.trim();

      if (namaToko.isEmpty) {
        SnackbarHelper.infoTop('Validasi', 'Nama toko harus diisi');
        return;
      }

      isLoading.value = true;

      final user = storage.read('saved_user');
      if (user == null || user is! Map) {
        throw Exception('User tidak ditemukan');
      }

      final ownerId = user['id'];

      final response = await ApiService.createCabangToko(
        namaToko: namaToko,
        alamat: alamat,
        telepon: telepon,
        ownerId: ownerId,
      );

      if (response['success'] == true) {
        // Set loading false first
        isLoading.value = false;

        // Close dialog
        Get.back(); // Close form dialog/page

        // Clear form
        namaTokoController.clear();
        alamatController.clear();
        teleponController.clear();

        // Show success message
        SnackbarHelper.infoTop('Berhasil', 'Cabang baru berhasil ditambahkan');

        // Refresh list
        await fetchCabangList();
      } else {
        isLoading.value = false;
        throw Exception(response['message'] ?? 'Gagal menambah cabang');
      }
    } catch (e) {
      isLoading.value = false;
      SnackbarHelper.infoTop('Error', e.toString());
    }
  }

  Future<void> deleteCabang(int tokoId) async {
    try {
      // Don't allow deleting current active toko
      if (tokoId == currentTokoId.value) {
        SnackbarHelper.infoTop(
          'Tidak Diizinkan',
          'Tidak dapat menghapus cabang yang sedang aktif',
        );
        return;
      }

      isLoading.value = true;

      final response = await ApiService.deleteCabangToko(tokoId);

      if (response['success'] == true) {
        SnackbarHelper.infoTop('Berhasil', 'Cabang berhasil dihapus');

        await fetchCabangList();
      } else {
        throw Exception(response['message'] ?? 'Gagal menghapus cabang');
      }
    } catch (e) {
      SnackbarHelper.infoTop('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
