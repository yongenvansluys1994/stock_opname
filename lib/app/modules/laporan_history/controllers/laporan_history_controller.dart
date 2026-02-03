import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/app/modules/stok_opname/models/history_model.dart';

class LaporanHistoryController extends GetxController {
  final GetStorage _storage = GetStorage();
  RxBool loading = false.obs;
  RxBool isDeleting = false.obs;
  Rx<DateTime> selectedDate = DateTime.now().obs;
  Rx<HistoryResponse?> historyData = Rx<HistoryResponse?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  String get formattedDate =>
      DateFormat('yyyy-MM-dd').format(selectedDate.value);

  Future<void> fetchHistory() async {
    loading.value = true;
    try {
      print('=== FETCH HISTORY START ===');
      print('Date: $formattedDate');

      final data = await ApiService.getHistory(formattedDate);

      if (data == null) {
        print('⚠️ History data is null');
        historyData.value = null;
      } else {
        print('✅ History fetched successfully');
        print('Total items: ${data.data.length}');
        print(
          'Summary - Total: ${data.summary.totalTransaksi}, Masuk: ${data.summary.totalMasuk}, Keluar: ${data.summary.totalKeluar}',
        );
        historyData.value = data;
      }
    } catch (e, stackTrace) {
      print('❌ Error in fetchHistory: $e');
      print('Stack trace: $stackTrace');
      Get.snackbar('Error', 'Gagal mengambil data riwayat: $e');
    } finally {
      loading.value = false;
      print('=== FETCH HISTORY END ===');
    }
  }

  void changeDate(DateTime newDate) {
    selectedDate.value = newDate;
    fetchHistory();
  }

  void previousDay() {
    selectedDate.value = selectedDate.value.subtract(const Duration(days: 1));
    fetchHistory();
  }

  void nextDay() {
    final today = DateTime.now();
    final tomorrow = selectedDate.value.add(const Duration(days: 1));
    // Normalize dates to midnight for proper comparison (ignore time)
    final todayNormalized = DateTime(today.year, today.month, today.day);
    final tomorrowNormalized = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);

    // Jangan bisa ke tanggal depan jika besok > hari ini
    if (!tomorrowNormalized.isAfter(todayNormalized)) {
      selectedDate.value = tomorrow;
      fetchHistory();
    }
  }

  void today() {
    selectedDate.value = DateTime.now();
    fetchHistory();
  }

  bool get isToday {
    final today = DateTime.now();
    // Normalize dates to midnight for proper comparison (ignore time)
    final todayNormalized = DateTime(today.year, today.month, today.day);
    final selectedNormalized = DateTime(
      selectedDate.value.year,
      selectedDate.value.month,
      selectedDate.value.day,
    );
    return selectedNormalized.isAtSameMomentAs(todayNormalized);
  }

  // Cek apakah user yang login adalah owner
  bool get isOwner {
    try {
      final user = _storage.read('saved_user');
      if (user != null && user is Map) {
        final role = user['role']?.toString();
        return role == 'owner';
      }
    } catch (e) {
      print('Error checking role: $e');
    }
    return false;
  }

  // Delete history item (hanya untuk owner)
  Future<void> deleteHistoryItem(int historyId, String bahanNama) async {
    if (isDeleting.value) return; // Prevent double click

    // Cek apakah user adalah owner
    if (!isOwner) {
      Get.snackbar(
        'Akses Ditolak',
        'Hanya Owner yang bisa menghapus riwayat transaksi',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.orange.shade100,
        colorText: Colors.orange.shade900,
      );
      return;
    }

    // Konfirmasi delete
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Hapus Transaksi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Anda akan menghapus transaksi:',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Text(
                bahanNama,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade900,
                ),
              ),
            ),
            SizedBox(height: 16),
            Text(
              '⚠️ Tindakan ini akan:',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            _buildDeleteWarningItem(Icons.delete_forever, 'Menghapus riwayat transaksi ini', true),
            SizedBox(height: 4),
            _buildDeleteWarningItem(Icons.trending_up, 'Mengembalikan stok (jika OUT) atau mengurangi stok (jika IN)', false),
            SizedBox(height: 4),
            _buildDeleteWarningItem(Icons.history, 'Data tidak dapat dikembalikan', true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('Batal', style: TextStyle(fontSize: 14)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Ya, Hapus',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (confirmed != true) return;

    isDeleting.value = true;
    try {
      final success = await ApiService.deleteHistory(historyId);

      if (success) {
        Get.snackbar(
          'Berhasil',
          'Transaksi berhasil dihapus',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
        );
        await fetchHistory(); // Refresh data
      } else {
        Get.snackbar(
          'Gagal',
          'Gagal menghapus transaksi',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade100,
          colorText: Colors.red.shade900,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Terjadi kesalahan: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isDeleting.value = false;
    }
  }

  Widget _buildDeleteWarningItem(IconData icon, String text, bool isDanger) {
    return Row(
      children: [
        Icon(icon, size: 16, color: isDanger ? Colors.red.shade700 : Colors.grey[700]),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isDanger ? Colors.red.shade800 : Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }
}
