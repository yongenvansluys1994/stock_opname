import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/app/modules/stok_opname/models/laporan_model.dart';
import 'package:stock_opname/app/services/excel_export_service.dart';
import 'package:stock_opname/widgets/snackbar.dart';

class LaporanController extends GetxController {
  RxBool loading = false.obs;
  Rx<DateTime> selectedDate = DateTime.now().obs;
  Rx<LaporanResponse?> laporanData = Rx<LaporanResponse?>(null);

  @override
  void onInit() {
    super.onInit();
    fetchLaporan();
  }

  String get formattedDate =>
      DateFormat('yyyy-MM-dd').format(selectedDate.value);

  Future<void> fetchLaporan() async {
    loading.value = true;
    try {
      final data = await ApiService.getLaporan(formattedDate);
      laporanData.value = data;
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengambil data laporan');
    } finally {
      loading.value = false;
    }
  }

  void changeDate(DateTime newDate) {
    selectedDate.value = newDate;
    fetchLaporan();
  }

  void previousDay() {
    selectedDate.value = selectedDate.value.subtract(const Duration(days: 1));
    fetchLaporan();
  }

  void nextDay() {
    final today = DateTime.now();
    final tomorrow = selectedDate.value.add(const Duration(days: 1));
    // Jangan bisa ke tanggal depan jika besok > hari ini
    if (tomorrow.year <= today.year &&
        tomorrow.month <= today.month &&
        tomorrow.day <= today.day) {
      selectedDate.value = tomorrow;
      fetchLaporan();
    }
  }

  bool get isToday {
    final today = DateTime.now();
    return selectedDate.value.year == today.year &&
        selectedDate.value.month == today.month &&
        selectedDate.value.day == today.day;
  }

  void today() {
    selectedDate.value = DateTime.now();
    fetchLaporan();
  }

  Future<void> exportToExcel() async {
    final data = laporanData.value;
    if (data == null || data.data.isEmpty) {
      SnackbarHelper.infoTop('Info', 'Tidak ada data untuk di export.');
      return;
    }

    try {
      print('=== Starting Excel Export ===');
      print('Date: $formattedDate');
      print('Data items: ${data.data.length}');
      SnackbarHelper.successTop('Processing', 'Membuat file Excel...');
      await ExcelExportService.exportLaporanToExcel(
        formattedDate,
        data.summary,
        data.data,
      );
      print('=== Excel Export Success ===');
    } catch (e, stackTrace) {
      print('=== CONTROLLER ERROR ===');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      SnackbarHelper.errorTop('Error', 'Gagal export: ${e.toString()}');
    }
  }
}
