import 'package:get/get.dart';
import '../controllers/cabang_toko_controller.dart';

class CabangTokoBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CabangTokoController>(() => CabangTokoController());
  }
}
