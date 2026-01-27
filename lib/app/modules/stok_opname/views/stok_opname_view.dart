import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import 'package:stock_opname/app/routes/app_pages.dart';
import 'package:stock_opname/widgets/app_drawer.dart';
import 'package:stock_opname/app/services/trial_service.dart';
import 'package:stock_opname/widgets/snackbar.dart';

import '../controllers/stok_opname_controller.dart';
import 'stok_out_view.dart';
import 'stok_in_view.dart';
import 'bahan_add_view.dart';
import 'bahan_edit_view.dart';
import 'daftar_bahan_view.dart';

class StokOpnameView extends GetView<StokOpnameController> {
  const StokOpnameView({super.key});

  // Helper function to check if user can edit/delete
  bool _canEditDelete() {
    final storage = GetStorage();
    final user = storage.read('saved_user');

    if (user == null || user is! Map) {
      print('DEBUG: User data null or not Map');
      return false;
    }

    final role = user['role']?.toString().toLowerCase() ?? '';
    final licenseToken = user['license_token'];

    print('DEBUG canEditDelete - Role: $role, License: $licenseToken');
    print('DEBUG Full user data: $user');

    // Admin SELALU punya akses (tidak perlu cek license)
    if (role == 'admin') {
      print('DEBUG: Role admin - punya akses PENUH');
      return true;
    }

    // Jika role pegawai/staff/user, tidak bisa edit/delete
    if (role == 'pegawai' || role == 'staff' || role == 'user') {
      print('DEBUG: Role adalah pegawai/staff/user - tidak punya akses');
      return false;
    }

    // Jika role owner, cek license token
    if (role == 'owner') {
      // Owner perlu license token yang valid (tidak null dan tidak kosong)
      final hasValidLicense =
          licenseToken != null && licenseToken.toString().trim().isNotEmpty;

      if (!hasValidLicense) {
        print('DEBUG: Owner tapi license_token kosong - tidak punya akses');
        print('DEBUG: License value: "$licenseToken"');
        return false;
      }
      print('DEBUG: Owner dengan license valid - punya akses');
      return true;
    }

    // Default: tidak punya akses untuk role lain
    print('DEBUG: Role tidak dikenali: "$role" - tidak punya akses');
    return false;
  }

  // Helper function to check if license warning should be shown
  bool _shouldShowLicenseWarning() {
    final storage = GetStorage();
    final user = storage.read('saved_user');

    if (user == null || user is! Map) return false;

    final role = user['role']?.toString().toLowerCase() ?? '';
    final licenseToken = user['license_token'];

    // Show warning jika owner atau admin tapi license_token null/kosong
    if (role == 'owner' || role == 'admin') {
      return licenseToken == null || licenseToken.toString().trim().isEmpty;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Cek jika ada pesan sukses pindah cabang dari arguments
    final args = Get.arguments;
    if (args != null && args is Map && args['switchCabangSuccess'] == true) {
      Future.delayed(Duration.zero, () {
        SnackbarHelper.infoTop(
          'Berhasil',
          args['message'] ?? 'Berhasil pindah cabang',
        );
      });
    }

    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);
    final trialService = Get.find<TrialService>();
    final canEditDelete = _canEditDelete();

    // Get toko name from storage
    final storage = GetStorage();
    final user = storage.read('saved_user');
    Widget appTitleWidget = Text(
      'YB Stock Opname',
      style: TextStyle(
        fontSize: isTabletLandscape ? 7.sp : 14.sp,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );

    if (user != null && user is Map) {
      final toko = user['toko'];
      if (toko != null && toko is Map) {
        final namaToko = toko['nama_toko'] ?? '';
        // If nama_toko bukan default " Store", pakai nama toko
        if (namaToko != " Store") {
          // Ambil maksimal 2 kata pertama dan ubah jadi kapital
          final processedNamaToko = namaToko
              .split(' ')
              .take(2)
              .join(' ')
              .toUpperCase();

          // Cek apakah lisensi aktif
          bool isPro = false;
          if (Get.isRegistered<TrialService>()) {
            final trialService = Get.find<TrialService>();
            isPro = !trialService.isTrial.value;
          }

          if (isPro) {
            // Tampilkan nama toko dengan label Pro yang keren
            appTitleWidget = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  processedNamaToko,
                  style: TextStyle(
                    fontSize: isTabletLandscape ? 7.sp : 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Text(
                    'PRO',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            );
          } else {
            appTitleWidget = Text(
              processedNamaToko,
              style: TextStyle(
                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            );
          }
        }
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawer: AppDrawer(),
      appBar: GradientAppBar(
        title: '', // Kosongkan title string
        titleWidget: appTitleWidget, // Gunakan widget custom
        toolbarHeight: 50,
        titleFontSize: isTabletLandscape ? 7.sp : 14.sp,
        // Perbesar ukuran icon drawer
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 13.w, color: Colors.white)
            : IconThemeData(size: 25.w, color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(Routes.LAPORAN_HISTORY),
            icon: Icon(Icons.history, size: isTabletLandscape ? 12.w : 29.w),
            tooltip: 'Riwayat Opname',
          ),
          if (canEditDelete) // Only show if user has permission
            IconButton(
              onPressed: () => Get.to(() => const BahanAddView()),
              icon: Icon(
                Icons.add_circle_outline,
                size: isTabletLandscape ? 12.w : 29.w,
              ),
              tooltip: 'Tambah Bahan',
            ),
        ],
      ),
      body: Obx(() {
        final summary = controller.todaySummary;
        final items = controller.filteredBahanList;
        final hasError = controller.error.value.isNotEmpty;
        final isLoading = controller.loading.value;

        return RefreshIndicator(
          onRefresh: () async {
            await controller.fetchBahan();
          },
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Trial Warning Banner
                  Obx(() {
                    if (trialService.shouldShowWarning ||
                        trialService.isExpired.value) {
                      return _TrialBanner(
                        trialService: trialService,
                        isTabletLandscape: isTabletLandscape,
                      );
                    }
                    return SizedBox.shrink();
                  }),

                  // License Warning Banner
                  if (_shouldShowLicenseWarning())
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: isTabletLandscape ? 4.h : 8.h,
                      ),
                      child: _LicenseBanner(
                        isTabletLandscape: isTabletLandscape,
                      ),
                    ),

                  // Header tanggal
                  _DateHeader(isTabletLandscape: isTabletLandscape),
                  SizedBox(height: isTabletLandscape ? 6.h : 8.h),
                  _QuickActions(
                    isTabletLandscape: isTabletLandscape,
                    onTambahStok: () => Get.to(() => const StokInView()),
                    onAmbilBahan: () => Get.to(() => const StokOutView()),
                    onLaporan: () => Get.toNamed(Routes.LAPORAN),
                  ),
                  SizedBox(height: isTabletLandscape ? 6.h : 12.h),
                  _SummaryCard(
                    summary: summary,
                    isTabletLandscape: isTabletLandscape,
                  ),
                  SizedBox(height: isTabletLandscape ? 6.h : 12.h),
                  // Search field
                  Obx(
                    () => TextField(
                      onChanged: (value) =>
                          controller.dashboardSearchQuery.value = value,
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Icons.search,
                          size: isTabletLandscape ? 10.w : 20.w,
                          color: AppColors.iconSecondary,
                        ),
                        suffixIcon: controller.dashboardSearchQuery.value.isNotEmpty
                            ? IconButton(
                                icon: Icon(
                                  Icons.clear,
                                  size: isTabletLandscape ? 10.w : 18.w,
                                  color: AppColors.iconSecondary,
                                ),
                                onPressed: () =>
                                    controller.dashboardSearchQuery.value = '',
                              )
                            : null,
                        hintText: 'Cari Nama Barang...',
                        hintStyle: TextStyle(
                          fontSize: isTabletLandscape ? 6.sp : 14.sp,
                          color: AppColors.textHint,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: isTabletLandscape ? 8.w : 12.w,
                          vertical: isTabletLandscape ? 6.h : 12.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            isTabletLandscape ? 8.r : 10.r,
                          ),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            isTabletLandscape ? 8.r : 10.r,
                          ),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            isTabletLandscape ? 8.r : 10.r,
                          ),
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                      ),
                      style: TextStyle(
                        fontSize: isTabletLandscape ? 6.sp : 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: isTabletLandscape ? 6.h : 8.h),
                  // List Bahan Header
                  InkWell(
                    onTap: () => Get.toNamed(Routes.DAFTAR_BAHAN),
                    borderRadius: BorderRadius.circular(
                      isTabletLandscape ? 6.r : 8.r,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTabletLandscape ? 4.w : 8.w,
                        vertical: isTabletLandscape ? 2.h : 4.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Daftar Bahan',
                                style: TextStyle(
                                  fontSize: isTabletLandscape ? 8.sp : 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(width: isTabletLandscape ? 2.w : 4.w),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: isTabletLandscape ? 6.sp : 12.sp,
                                color: AppColors.textPrimary,
                              ),
                            ],
                          ),
                          if (items.isNotEmpty)
                            Text(
                              '${items.length} item',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 6.sp : 12.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Daftar Bahan Section
                  if (isLoading)
                    const Center(child: CircularProgressIndicator())
                  else if (hasError)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_off,
                            size: isTabletLandscape ? 30.sp : 64.sp,
                            color: Colors.red.shade300,
                          ),
                          SizedBox(height: isTabletLandscape ? 8.h : 16.h),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isTabletLandscape ? 20.w : 32.w,
                            ),
                            child: Text(
                              controller.error.value,
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                                color: Colors.grey.shade700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          SizedBox(height: isTabletLandscape ? 12.h : 24.h),
                          ElevatedButton.icon(
                            onPressed: () => controller.fetchBahan(),
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              'Coba Lagi',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 6.sp : 14.sp,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                horizontal: isTabletLandscape ? 12.w : 24.w,
                                vertical: isTabletLandscape ? 6.h : 12.h,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (items.isEmpty)
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: isTabletLandscape ? 30.sp : 64.sp,
                            color: Colors.grey.shade400,
                          ),
                          SizedBox(height: isTabletLandscape ? 8.h : 16.h),
                          Text(
                            'Belum ada data bahan',
                            style: TextStyle(
                              fontSize: isTabletLandscape ? 8.sp : 16.sp,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                          if (canEditDelete) ...[
                            Text(
                              'Klik tombol + di atas untuk menambah bahan pertama',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 6.sp : 14.sp,
                                color: Colors.grey.shade500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: isTabletLandscape ? 12.h : 24.h),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  Get.to(() => const BahanAddView()),
                              icon: const Icon(Icons.add_circle_outline),
                              label: Text(
                                'Tambah Bahan Pertama',
                                style: TextStyle(
                                  fontSize: isTabletLandscape ? 6.sp : 14.sp,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: isTabletLandscape ? 12.w : 24.w,
                                  vertical: isTabletLandscape ? 6.h : 12.h,
                                ),
                              ),
                            ),
                          ] else ...[
                            Text(
                              'Hubungi owner atau admin untuk menambah bahan',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 6.sp : 14.sp,
                                color: Colors.grey.shade500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                        horizontal: isTabletLandscape ? 6.w : 12.w,
                        vertical: isTabletLandscape ? 4.h : 8.h,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: isTabletLandscape ? 4.h : 6.h),
                      itemBuilder: (_, i) {
                        final b = items[i];
                        final sisa = b.stokAkhir;
                        final indicator = _indicatorFor(sisa);
                        return Slidable(
                          key: ValueKey(b.id),
                          enabled:
                              canEditDelete, // Disable slide if no permission
                          endActionPane: canEditDelete
                              ? ActionPane(
                                  motion: const ScrollMotion(),
                                  children: [
                                    SlidableAction(
                                      onPressed: (_) =>
                                          Get.to(() => BahanEditView(bahan: b)),
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                      icon: Icons.edit,
                                      label: 'Edit',
                                    ),
                                    SlidableAction(
                                      onPressed: (_) =>
                                          controller.deleteBahan(b.id),
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                      icon: Icons.delete,
                                      label: 'Hapus',
                                    ),
                                  ],
                                )
                              : null, // No actions if no permission
                          child: Container(
                            padding: EdgeInsets.all(
                              isTabletLandscape ? 3.w : 12.w,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(
                                isTabletLandscape ? 8.r : 10.r,
                              ),
                              border: Border.all(color: AppColors.divider),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: isTabletLandscape ? 16.w : 32.w,
                                  height: isTabletLandscape ? 16.w : 32.w,
                                  decoration: BoxDecoration(
                                    color: indicator.color.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    indicator.icon,
                                    color: indicator.color,
                                    size: isTabletLandscape ? 8.w : 16.w,
                                  ),
                                ),
                                SizedBox(width: isTabletLandscape ? 6.w : 12.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.nama,
                                        style: TextStyle(
                                          fontSize: isTabletLandscape
                                              ? 7.sp
                                              : 15.sp,
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(
                                        height: isTabletLandscape ? 2.h : 4.h,
                                      ),
                                      Row(
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: isTabletLandscape
                                                  ? 3.w
                                                  : 6.w,
                                              vertical: isTabletLandscape
                                                  ? 1.h
                                                  : 2.h,
                                            ),
                                            decoration: BoxDecoration(
                                              color: indicator.color
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(4.r),
                                            ),
                                            child: Text(
                                              indicator.label,
                                              style: TextStyle(
                                                fontSize: isTabletLandscape
                                                    ? 5.sp
                                                    : 10.sp,
                                                color: indicator.color,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: isTabletLandscape
                                                ? 4.w
                                                : 8.w,
                                          ),
                                          Text(
                                            '$sisa ${b.satuan}',
                                            style: TextStyle(
                                              fontSize: isTabletLandscape
                                                  ? 6.sp
                                                  : 12.sp,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: AppColors.textHint,
                                  size: isTabletLandscape ? 10.w : 18.w,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _DateHeader extends StatelessWidget {
  final bool isTabletLandscape;
  const _DateHeader({required this.isTabletLandscape});

  String _getDayName(int weekday) {
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return days[weekday - 1];
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayName = _getDayName(now.weekday);
    final dateFormatted = '${now.day} ${_getMonthName(now.month)} ${now.year}';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTabletLandscape ? 8.w : 12.w,
        vertical: isTabletLandscape ? 4.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isTabletLandscape ? 8.r : 10.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isTabletLandscape ? 4.w : 8.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(
                isTabletLandscape ? 6.r : 8.r,
              ),
            ),
            child: Icon(
              Icons.calendar_today,
              color: AppColors.primary,
              size: isTabletLandscape ? 10.w : 18.w,
            ),
          ),
          SizedBox(width: isTabletLandscape ? 6.w : 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${dayName}, ${dateFormatted}",
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final bool isTabletLandscape;
  final VoidCallback onTambahStok;
  final VoidCallback onAmbilBahan;
  final VoidCallback onLaporan;
  const _QuickActions({
    required this.isTabletLandscape,
    required this.onTambahStok,
    required this.onAmbilBahan,
    required this.onLaporan,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _GradientButton(
            onPressed: onTambahStok,
            icon: Icons.add_box_rounded,
            label: 'Tambah\nStok',
            gradient: const LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            ),
            isTabletLandscape: isTabletLandscape,
          ),
        ),
        SizedBox(width: isTabletLandscape ? 6.w : 12.w),
        Expanded(
          child: _GradientButton(
            onPressed: onAmbilBahan,
            icon: Icons.shopping_basket_rounded,
            label: 'Ambil\nBahan',
            gradient: const LinearGradient(
              colors: [Color(0xFFf093fb), Color(0xFFf5576c)],
            ),
            isTabletLandscape: isTabletLandscape,
          ),
        ),
        SizedBox(width: isTabletLandscape ? 6.w : 12.w),
        Expanded(
          child: _GradientButton(
            onPressed: onLaporan,
            icon: Icons.bar_chart_rounded,
            label: 'Lihat\nLaporan',
            gradient: const LinearGradient(
              colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
            ),
            isTabletLandscape: isTabletLandscape,
          ),
        ),
      ],
    );
  }
}

class _GradientButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Gradient gradient;
  final bool isTabletLandscape;

  const _GradientButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.gradient,
    required this.isTabletLandscape,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isTabletLandscape ? 8.h : 16.h,
              horizontal: isTabletLandscape ? 4.w : 8.w,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: isTabletLandscape ? 12.sp : 28.sp,
                ),
                SizedBox(height: isTabletLandscape ? 4.h : 6.h),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isTabletLandscape ? 6.sp : 12.sp,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends GetView<StokOpnameController> {
  final ({int totalSku, int habis, int hampirHabis, int aman}) summary;
  final bool isTabletLandscape;
  const _SummaryCard({required this.summary, required this.isTabletLandscape});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _SummaryItem(
              icon: Icons.apps,
              color: AppColors.primary,
              label: 'Semua',
              value: summary.totalSku,
              isTabletLandscape: isTabletLandscape,
              filterKey: 'semua',
              isSelected: controller.statusFilter.value == 'semua',
              onTap: () => controller.statusFilter.value = 'semua',
            ),
            SizedBox(width: isTabletLandscape ? 4.w : 8.w),
            _SummaryItem(
              icon: Icons.error_outline,
              color: Colors.red,
              label: 'Habis',
              value: summary.habis,
              isTabletLandscape: isTabletLandscape,
              filterKey: 'habis',
              isSelected: controller.statusFilter.value == 'habis',
              onTap: () => controller.statusFilter.value = 'habis',
            ),
            SizedBox(width: isTabletLandscape ? 4.w : 8.w),
            _SummaryItem(
              icon: Icons.warning_amber_rounded,
              color: Colors.orange,
              label: 'Hampir Habis',
              value: summary.hampirHabis,
              isTabletLandscape: isTabletLandscape,
              filterKey: 'hampir_habis',
              isSelected: controller.statusFilter.value == 'hampir_habis',
              onTap: () => controller.statusFilter.value = 'hampir_habis',
            ),
            SizedBox(width: isTabletLandscape ? 4.w : 8.w),
            _SummaryItem(
              icon: Icons.check_circle_outline,
              color: Colors.green,
              label: 'Aman',
              value: summary.aman,
              isTabletLandscape: isTabletLandscape,
              filterKey: 'aman',
              isSelected: controller.statusFilter.value == 'aman',
              onTap: () => controller.statusFilter.value = 'aman',
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final bool isTabletLandscape;
  final String filterKey;
  final bool isSelected;
  final VoidCallback onTap;

  const _SummaryItem({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.isTabletLandscape,
    required this.filterKey,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(isTabletLandscape ? 6.r : 8.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTabletLandscape ? 4.w : 8.w,
          vertical: isTabletLandscape ? 2.h : 6.h,
        ),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(isTabletLandscape ? 6.r : 8.r),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: isTabletLandscape ? 12.w : 24.w,
              height: isTabletLandscape ? 12.w : 24.w,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: color,
                size: isTabletLandscape ? 6.w : 12.w,
              ),
            ),
            SizedBox(width: isTabletLandscape ? 3.w : 6.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isTabletLandscape ? 4.sp : 9.sp,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: isTabletLandscape ? 7.sp : 14.sp,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

_Indicator _indicatorFor(int sisa) {
  if (sisa <= 0) {
    return const _Indicator(
      icon: Icons.dangerous_rounded,
      color: Colors.red,
      label: 'Habis',
    );
  } else if (sisa <= 5) {
    return const _Indicator(
      icon: Icons.warning_amber_rounded,
      color: Colors.orange,
      label: 'Hampir Habis',
    );
  } else {
    return const _Indicator(
      icon: Icons.check_circle_rounded,
      color: Colors.green,
      label: 'Aman',
    );
  }
}

class _Indicator {
  final IconData icon;
  final Color color;
  final String label;
  const _Indicator({
    required this.icon,
    required this.color,
    required this.label,
  });
}

class _TrialBanner extends StatelessWidget {
  final TrialService trialService;
  final bool isTabletLandscape;

  const _TrialBanner({
    required this.trialService,
    required this.isTabletLandscape,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: isTabletLandscape ? 4.h : 8.h),
      padding: EdgeInsets.symmetric(
        horizontal: isTabletLandscape ? 6.w : 10.w,
        vertical: isTabletLandscape ? 3.h : 6.h,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: trialService.isExpired.value
              ? [Colors.red.shade400, Colors.red.shade600]
              : [Colors.orange.shade400, Colors.orange.shade600],
        ),
        borderRadius: BorderRadius.circular(isTabletLandscape ? 6.r : 8.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Icon(
            trialService.isExpired.value ? Icons.lock : Icons.schedule,
            color: Colors.white,
            size: isTabletLandscape ? 10.sp : 16.sp,
          ),
          SizedBox(width: isTabletLandscape ? 4.w : 8.w),
          Expanded(
            child: Text(
              trialService.statusMessage,
              style: TextStyle(
                fontSize: isTabletLandscape ? 6.sp : 11.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: isTabletLandscape ? 4.w : 6.w),
          ElevatedButton(
            onPressed: () => Get.toNamed(Routes.LICENSE),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: trialService.isExpired.value
                  ? Colors.red
                  : Colors.orange,
              padding: EdgeInsets.symmetric(
                horizontal: isTabletLandscape ? 5.w : 10.w,
                vertical: isTabletLandscape ? 2.h : 4.h,
              ),
              minimumSize: Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  isTabletLandscape ? 4.r : 6.r,
                ),
              ),
            ),
            child: Text(
              'Aktivasi',
              style: TextStyle(
                fontSize: isTabletLandscape ? 6.sp : 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LicenseBanner extends StatelessWidget {
  final bool isTabletLandscape;
  const _LicenseBanner({required this.isTabletLandscape});

  @override
  Widget build(BuildContext context) {
    final storage = GetStorage();
    final user = storage.read('saved_user');

    String role = 'user';
    if (user != null && user is Map) {
      role = user['role']?.toString().toLowerCase() ?? 'user';
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isTabletLandscape ? 6.w : 10.w,
        vertical: isTabletLandscape ? 3.h : 6.h,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.red.shade400, Colors.red.shade600],
        ),
        borderRadius: BorderRadius.circular(isTabletLandscape ? 6.r : 8.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_rounded,
            color: Colors.white,
            size: isTabletLandscape ? 10.sp : 16.sp,
          ),
          SizedBox(width: isTabletLandscape ? 4.w : 8.w),
          Expanded(
            child: Text(
              role == 'owner'
                  ? 'Lisensi belum diaktifkan - Fitur terbatas'
                  : 'Lisensi belum diaktifkan',
              style: TextStyle(
                fontSize: isTabletLandscape ? 6.sp : 11.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: isTabletLandscape ? 4.w : 6.w),
          ElevatedButton(
            onPressed: () => Get.toNamed(Routes.LICENSE),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.red,
              padding: EdgeInsets.symmetric(
                horizontal: isTabletLandscape ? 5.w : 10.w,
                vertical: isTabletLandscape ? 2.h : 4.h,
              ),
              minimumSize: Size(0, 0),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  isTabletLandscape ? 4.r : 6.r,
                ),
              ),
            ),
            child: Text(
              'Aktivasi',
              style: TextStyle(
                fontSize: isTabletLandscape ? 6.sp : 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
