import 'package:get/get.dart';
import '../controllers/laporan_history_controller.dart';

class LaporanHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LaporanHistoryController>(() => LaporanHistoryController());
  }
}
