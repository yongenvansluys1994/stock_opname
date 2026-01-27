import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import 'package:stock_opname/app/routes/app_pages.dart';

import '../controllers/stok_opname_controller.dart';
import 'bahan_add_view.dart';
import 'bahan_edit_view.dart';

class DaftarBahanView extends GetView<StokOpnameController> {
  const DaftarBahanView({super.key});

  // Helper function to check if user can edit/delete
  bool _canEditDelete() {
    final storage = GetStorage();
    final user = storage.read('saved_user');

    if (user == null || user is! Map) {
      return false;
    }

    final role = user['role']?.toString().toLowerCase() ?? '';
    final licenseToken = user['license_token'];

    // Admin SELALU punya akses (tidak perlu cek license)
    if (role == 'admin') {
      return true;
    }

    // Jika role pegawai/staff/user, tidak bisa edit/delete
    if (role == 'pegawai' || role == 'staff' || role == 'user') {
      return false;
    }

    // Jika role owner, cek license token
    if (role == 'owner') {
      final hasValidLicense =
          licenseToken != null && licenseToken.toString().trim().isNotEmpty;
      return hasValidLicense;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);
    final canEditDelete = _canEditDelete();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(
        title: 'Daftar Bahan',
        titleFontSize: isTabletLandscape ? 7.sp : 14.sp,
        toolbarHeight: 50,
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 13.w, color: Colors.white)
            : IconThemeData(size: 25.w, color: Colors.white),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
            child: OutlinedButton(
              onPressed: () => Get.toNamed(Routes.TRANSFER_BAHAN),
              child: Text(
                'Transfer',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 6.sp : 12.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 2),
                foregroundColor: Colors.white,
                backgroundColor: Colors.transparent,
                padding: EdgeInsets.symmetric(
                  horizontal: isTabletLandscape ? 8.w : 12.w,
                  vertical: isTabletLandscape ? 4.h : 8.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          if (canEditDelete)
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
        final items = controller.filteredBahanList;
        final hasError = controller.error.value.isNotEmpty;
        final isLoading = controller.loading.value;

        return RefreshIndicator(
          onRefresh: () async {
            await controller.fetchBahan();
          },
          color: AppColors.primary,
          child: Column(
            children: [
              // Search field
              Padding(
                padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
                child: Obx(
                  () => TextField(
                    onChanged: (value) => controller.dashboardSearchQuery.value = value,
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
              ),

              // Item count
              if (items.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTabletLandscape ? 6.w : 12.w,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(
                          fontSize: isTabletLandscape ? 7.sp : 14.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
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

              SizedBox(height: isTabletLandscape ? 6.h : 8.h),

              // List content
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : hasError
                    ? Center(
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
                    : items.isEmpty
                    ? Center(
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
                    : ListView.separated(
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
                            enabled: canEditDelete,
                            endActionPane: canEditDelete
                                ? ActionPane(
                                    motion: const ScrollMotion(),
                                    children: [
                                      SlidableAction(
                                        onPressed: (_) => Get.to(
                                          () => BahanEditView(bahan: b),
                                        ),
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
                                : null,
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
                                  SizedBox(
                                    width: isTabletLandscape ? 6.w : 12.w,
                                  ),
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
              ),
            ],
          ),
        );
      }),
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
