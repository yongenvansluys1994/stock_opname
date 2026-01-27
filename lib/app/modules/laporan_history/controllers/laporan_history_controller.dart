import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/app/modules/stok_opname/models/history_model.dart';

class LaporanHistoryController extends GetxController {
  RxBool loading = false.obs;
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
    if (tomorrow.year <= today.year &&
        tomorrow.month <= today.month &&
        tomorrow.day <= today.day) {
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
    return selectedDate.value.year == today.year &&
        selectedDate.value.month == today.month &&
        selectedDate.value.day == today.day;
  }
}
