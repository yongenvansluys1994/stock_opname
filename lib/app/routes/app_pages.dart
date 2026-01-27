import 'package:get/get.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/laporan/bindings/laporan_binding.dart';
import '../modules/laporan/views/laporan_view.dart';
import '../modules/laporan_history/bindings/laporan_history_binding.dart';
import '../modules/laporan_history/views/laporan_history_view.dart';
import '../modules/license/bindings/license_binding.dart';
import '../modules/license/views/license_view.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/views/login_view.dart';
import '../modules/register/bindings/register_binding.dart';
import '../modules/register/views/register_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/views/settings_view.dart';
import '../modules/stok_opname/bindings/stok_opname_binding.dart';
import '../modules/stok_opname/views/stok_opname_view.dart';
import '../modules/stok_opname/views/daftar_bahan_view.dart';
import '../modules/stok_opname/views/transfer_bahan_view.dart';
import '../modules/user_management/bindings/user_management_binding.dart';
import '../modules/user_management/views/user_management_view.dart';
import '../modules/cabang_toko/bindings/cabang_toko_binding.dart';
import '../modules/cabang_toko/views/cabang_toko_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.LOGIN;

  static final routes = [
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: _Paths.REGISTER,
      page: () => RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: _Paths.STOK_OPNAME,
      page: () => const StokOpnameView(),
      binding: StokOpnameBinding(),
    ),
    GetPage(
      name: _Paths.DAFTAR_BAHAN,
      page: () => const DaftarBahanView(),
      binding: StokOpnameBinding(),
    ),
    GetPage(
      name: _Paths.TRANSFER_BAHAN,
      page: () => const TransferBahanView(),
      binding: StokOpnameBinding(),
    ),
    GetPage(
      name: _Paths.LAPORAN,
      page: () => const LaporanView(),
      binding: LaporanBinding(),
    ),
    GetPage(
      name: _Paths.LAPORAN_HISTORY,
      page: () => const LaporanHistoryView(),
      binding: LaporanHistoryBinding(),
    ),
    GetPage(
      name: _Paths.USER_MANAGEMENT,
      page: () => const UserManagementView(),
      binding: UserManagementBinding(),
    ),
    GetPage(
      name: _Paths.LICENSE,
      page: () => const LicenseView(),
      binding: LicenseBinding(),
    ),
    GetPage(
      name: _Paths.SETTINGS,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: _Paths.CABANG_TOKO,
      page: () => const CabangTokoView(),
      binding: CabangTokoBinding(),
    ),
  ];
}
