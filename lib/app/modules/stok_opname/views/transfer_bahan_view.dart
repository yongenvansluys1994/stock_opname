import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/modules/stok_opname/models/bahan_model.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import 'package:stock_opname/app/services/api_service.dart';

import '../controllers/stok_opname_controller.dart';

class TransferBahanView extends GetView<StokOpnameController> {
  const TransferBahanView({super.key});

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);
    final storage = GetStorage();

    // Observable list untuk bahan yang dipilih
    final selectedBahan = <int>[].obs;

    // Observable untuk cabang tujuan yang dipilih
    final selectedCabang = Rxn<Map<String, dynamic>>();

    // Data cabang dari API
    final cabangList = <Map<String, dynamic>>[].obs;
    final isLoadingCabang = false.obs;
    final currentTokoId = 0.obs;

    // Load current toko ID
    final user = storage.read('saved_user');
    if (user != null && user is Map) {
      final toko = user['toko'];
      if (toko != null && toko is Map) {
        currentTokoId.value = toko['id'] ?? 0;
      }
    }

    // Fetch cabang list dari API
    Future<void> fetchCabangList() async {
      try {
        isLoadingCabang.value = true;

        final user = storage.read('saved_user');
        if (user == null || user is! Map) {
          throw Exception('User tidak ditemukan');
        }

        final ownerId = user['id'];
        print('=== Fetching cabang for owner: $ownerId ===');

        final response = await ApiService.getCabangToko(ownerId);

        if (response['success'] == true) {
          final data = response['data'] as List;
          // Filter out current toko (tidak bisa transfer ke toko sendiri)
          final filteredData = data
              .where((toko) => toko['id'] != currentTokoId.value)
              .toList();
          cabangList.value = filteredData
              .map((e) => e as Map<String, dynamic>)
              .toList();
          print('Cabang loaded: ${cabangList.length} items');
        } else {
          Get.snackbar(
            'Error',
            response['message'] ?? 'Gagal mengambil data cabang',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        print('Error fetching cabang: $e');
        Get.snackbar(
          'Error',
          'Gagal mengambil data cabang: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } finally {
        isLoadingCabang.value = false;
      }
    }

    // Fetch cabang list saat pertama kali
    fetchCabangList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(
        title: 'Transfer Bahan',
        titleFontSize: isTabletLandscape ? 7.sp : 14.sp,
        toolbarHeight: 50,
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 13.w, color: Colors.white)
            : IconThemeData(size: 25.w, color: Colors.white),
      ),
      body: Obx(() {
        final items = controller.filteredBahanList;
        final isLoading = controller.loading.value;

        return Column(
          children: [
            SizedBox(height: 4.h),
            // Pilih Cabang Tujuan
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTabletLandscape ? 4.w : 8.w,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pilih Cabang Tujuan',
                    style: TextStyle(
                      fontSize: isTabletLandscape ? 7.sp : 14.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                  Obx(
                    () => InkWell(
                      onTap: isLoadingCabang.value
                          ? null
                          : () {
                              if (cabangList.isEmpty) {
                                Get.snackbar(
                                  'Info',
                                  'Tidak ada cabang lain yang tersedia',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: Colors.orange,
                                  colorText: Colors.white,
                                );
                                return;
                              }
                              _showCabangSelector(
                                context,
                                cabangList,
                                selectedCabang,
                                isTabletLandscape,
                                isLoadingCabang,
                              );
                            },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isTabletLandscape ? 5.w : 8.w,
                          vertical: isTabletLandscape ? 3.h : 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            isTabletLandscape ? 8.r : 10.r,
                          ),
                          border: Border.all(
                            color: selectedCabang.value != null
                                ? AppColors.primary
                                : AppColors.border,
                            width: selectedCabang.value != null ? 2 : 1,
                          ),
                        ),
                        child: isLoadingCabang.value
                            ? Row(
                                children: [
                                  SizedBox(
                                    width: isTabletLandscape ? 10.w : 20.w,
                                    height: isTabletLandscape ? 10.w : 20.w,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: isTabletLandscape ? 6.w : 12.w,
                                  ),
                                  Text(
                                    'Memuat data cabang...',
                                    style: TextStyle(
                                      fontSize: isTabletLandscape
                                          ? 7.sp
                                          : 14.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Icon(
                                    Icons.store_outlined,
                                    color: selectedCabang.value != null
                                        ? AppColors.primary
                                        : AppColors.iconSecondary,
                                    size: isTabletLandscape ? 10.w : 20.w,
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
                                          selectedCabang.value?['nama_toko'] ??
                                              'Pilih Cabang Tujuan',
                                          style: TextStyle(
                                            fontSize: isTabletLandscape
                                                ? 7.sp
                                                : 14.sp,
                                            fontWeight: FontWeight.w600,
                                            color: selectedCabang.value != null
                                                ? AppColors.textPrimary
                                                : AppColors.textHint,
                                          ),
                                        ),
                                        if (selectedCabang.value != null) ...[
                                          SizedBox(
                                            height: isTabletLandscape
                                                ? 2.h
                                                : 4.h,
                                          ),
                                          Text(
                                            selectedCabang.value?['alamat'] ??
                                                '',
                                            style: TextStyle(
                                              fontSize: isTabletLandscape
                                                  ? 6.sp
                                                  : 11.sp,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColors.iconSecondary,
                                    size: isTabletLandscape ? 12.w : 24.w,
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: isTabletLandscape ? 8.h : 16.h),

            // Search field
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTabletLandscape ? 4.w : 8.w,
              ),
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
                            onPressed: () => controller.dashboardSearchQuery.value = '',
                          )
                        : null,
                    hintText: 'Cari Nama Barang...',
                    hintStyle: TextStyle(
                      fontSize: isTabletLandscape ? 6.sp : 14.sp,
                      color: AppColors.textHint,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isTabletLandscape ? 5.w : 8.w,
                      vertical: isTabletLandscape ? 3.h : 6.h,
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
                  style: TextStyle(fontSize: isTabletLandscape ? 6.sp : 14.sp),
                ),
              ),
            ),

            SizedBox(height: isTabletLandscape ? 6.h : 12.h),

            // List Bahan dengan Checkbox
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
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

                        return Obx(
                          () => InkWell(
                            onTap: () {
                              if (selectedBahan.contains(b.id)) {
                                selectedBahan.remove(b.id);
                              } else {
                                selectedBahan.add(b.id);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.all(
                                isTabletLandscape ? 3.w : 6.w,
                              ),
                              decoration: BoxDecoration(
                                color: selectedBahan.contains(b.id)
                                    ? AppColors.primary.withOpacity(0.08)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(
                                  isTabletLandscape ? 6.r : 8.r,
                                ),
                                border: Border.all(
                                  color: selectedBahan.contains(b.id)
                                      ? AppColors.primary
                                      : AppColors.divider,
                                  width: selectedBahan.contains(b.id) ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Checkbox
                                  Container(
                                    width: isTabletLandscape ? 8.w : 16.w,
                                    height: isTabletLandscape ? 8.w : 16.w,
                                    decoration: BoxDecoration(
                                      color: selectedBahan.contains(b.id)
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(3.r),
                                      border: Border.all(
                                        color: selectedBahan.contains(b.id)
                                            ? AppColors.primary
                                            : AppColors.divider,
                                        width: 2,
                                      ),
                                    ),
                                    child: selectedBahan.contains(b.id)
                                        ? Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: isTabletLandscape
                                                ? 6.w
                                                : 12.w,
                                          )
                                        : null,
                                  ),
                                  SizedBox(
                                    width: isTabletLandscape ? 3.w : 6.w,
                                  ),
                                  // Icon status
                                  Container(
                                    width: isTabletLandscape ? 10.w : 20.w,
                                    height: isTabletLandscape ? 10.w : 20.w,
                                    decoration: BoxDecoration(
                                      color: indicator.color.withOpacity(0.08),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      indicator.icon,
                                      color: indicator.color,
                                      size: isTabletLandscape ? 6.w : 12.w,
                                    ),
                                  ),
                                  SizedBox(
                                    width: isTabletLandscape ? 3.w : 6.w,
                                  ),
                                  // Info bahan
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          b.nama,
                                          style: TextStyle(
                                            fontSize: isTabletLandscape
                                                ? 5.sp
                                                : 11.sp,
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(
                                          height: isTabletLandscape ? 1.h : 2.h,
                                        ),
                                        Row(
                                          children: [
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: isTabletLandscape
                                                    ? 2.w
                                                    : 4.w,
                                                vertical: isTabletLandscape
                                                    ? 0.5.h
                                                    : 1.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: indicator.color
                                                    .withOpacity(0.08),
                                                borderRadius:
                                                    BorderRadius.circular(3.r),
                                              ),
                                              child: Text(
                                                indicator.label,
                                                style: TextStyle(
                                                  fontSize: isTabletLandscape
                                                      ? 4.sp
                                                      : 8.sp,
                                                  color: indicator.color,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: isTabletLandscape
                                                  ? 2.w
                                                  : 4.w,
                                            ),
                                            Text(
                                              '$sisa ${b.satuan}',
                                              style: TextStyle(
                                                fontSize: isTabletLandscape
                                                    ? 4.5.sp
                                                    : 9.sp,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Tombol Transfer (Fixed di bawah)
            Obx(
              () => selectedBahan.isNotEmpty && selectedCabang.value != null
                  ? Container(
                      padding: EdgeInsets.all(isTabletLandscape ? 8.w : 16.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              _showTransferConfirmation(
                                context,
                                selectedBahan.toList(),
                                selectedCabang.value!,
                                items,
                                isTabletLandscape,
                              );
                            },
                            icon: Icon(
                              Icons.send,
                              size: isTabletLandscape ? 10.sp : 18.sp,
                            ),
                            label: Text(
                              'Transfer ${selectedBahan.length} Bahan ke ${selectedCabang.value!['nama_toko']}',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                vertical: isTabletLandscape ? 8.h : 16.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  isTabletLandscape ? 8.r : 12.r,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      }),
    );
  }

  void _showCabangSelector(
    BuildContext context,
    RxList<Map<String, dynamic>> cabangList,
    Rxn<Map<String, dynamic>> selectedCabang,
    bool isTabletLandscape,
    RxBool isLoadingCabang,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(isTabletLandscape ? 12.r : 20.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.symmetric(
                vertical: isTabletLandscape ? 6.h : 12.h,
              ),
              width: isTabletLandscape ? 20.w : 40.w,
              height: isTabletLandscape ? 2.h : 4.h,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            // Title
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isTabletLandscape ? 10.w : 20.w,
              ),
              child: Text(
                'Pilih Cabang Tujuan',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 8.sp : 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),
            // List cabang
            Flexible(
              child: Obx(
                () => isLoadingCabang.value
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(
                            isTabletLandscape ? 10.h : 20.h,
                          ),
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : cabangList.isEmpty
                    ? Center(
                        child: Padding(
                          padding: EdgeInsets.all(
                            isTabletLandscape ? 10.h : 20.h,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.store_outlined,
                                size: isTabletLandscape ? 30.sp : 48.sp,
                                color: Colors.grey.shade400,
                              ),
                              SizedBox(height: isTabletLandscape ? 6.h : 12.h),
                              Text(
                                'Tidak ada cabang lain',
                                style: TextStyle(
                                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: isTabletLandscape ? 2.h : 4.h),
                              Text(
                                'Silakan tambahkan cabang baru\ndi menu Kelola Cabang Toko',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isTabletLandscape ? 6.sp : 12.sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(
                          horizontal: isTabletLandscape ? 10.w : 20.w,
                          vertical: isTabletLandscape ? 4.h : 8.h,
                        ),
                        itemCount: cabangList.length,
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: AppColors.divider),
                        itemBuilder: (_, i) {
                          final cabang = cabangList[i];
                          return ListTile(
                            onTap: () {
                              selectedCabang.value = cabang;
                              Navigator.pop(context);
                            },
                            leading: Container(
                              width: isTabletLandscape ? 20.w : 40.w,
                              height: isTabletLandscape ? 20.w : 40.w,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  isTabletLandscape ? 6.r : 8.r,
                                ),
                              ),
                              child: Icon(
                                Icons.store,
                                color: AppColors.primary,
                                size: isTabletLandscape ? 10.w : 20.w,
                              ),
                            ),
                            title: Text(
                              cabang['nama_toko'] ?? '',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              cabang['alamat'] ?? '',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 6.sp : 12.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: isTabletLandscape ? 6.sp : 12.sp,
                              color: AppColors.iconSecondary,
                            ),
                          );
                        },
                      ),
              ),
            ),
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),
          ],
        ),
      ),
    );
  }

  void _showTransferConfirmation(
    BuildContext context,
    List<int> selectedBahanIds,
    Map<String, dynamic> targetCabang,
    List<Bahan> allItems,
    bool isTabletLandscape,
  ) {
    final selectedItems = allItems
        .where((item) => selectedBahanIds.contains(item.id))
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(isTabletLandscape ? 10.r : 16.r),
        ),
        title: Row(
          children: [
            Icon(
              Icons.send,
              color: AppColors.primary,
              size: isTabletLandscape ? 12.sp : 20.sp,
            ),
            SizedBox(width: isTabletLandscape ? 4.w : 8.w),
            Text(
              'Konfirmasi Transfer',
              style: TextStyle(
                fontSize: isTabletLandscape ? 8.sp : 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Anda akan mentransfer ${selectedItems.length} bahan ke:',
              style: TextStyle(fontSize: isTabletLandscape ? 7.sp : 14.sp),
            ),
            SizedBox(height: isTabletLandscape ? 6.h : 12.h),
            Container(
              padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(
                  isTabletLandscape ? 6.r : 8.r,
                ),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.store,
                        color: AppColors.primary,
                        size: isTabletLandscape ? 10.sp : 16.sp,
                      ),
                      SizedBox(width: isTabletLandscape ? 4.w : 8.w),
                      Expanded(
                        child: Text(
                          targetCabang['nama_toko'] ?? '',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 7.sp : 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isTabletLandscape ? 2.h : 4.h),
                  Text(
                    targetCabang['alamat'] ?? '',
                    style: TextStyle(
                      fontSize: isTabletLandscape ? 6.sp : 12.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),
            Text(
              'Daftar Bahan:',
              style: TextStyle(
                fontSize: isTabletLandscape ? 7.sp : 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: isTabletLandscape ? 4.h : 8.h),
            SizedBox(
              height: isTabletLandscape ? 48.h : 80.h,
              child: SingleChildScrollView(
                child: Column(
                  children: selectedItems.map((item) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: isTabletLandscape ? 1.h : 2.h,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: isTabletLandscape ? 5.sp : 10.sp,
                          ),
                          SizedBox(width: isTabletLandscape ? 1.w : 2.w),
                          Expanded(
                            child: Text(
                              '${item.nama} (${item.stokAkhir} ${item.satuan})',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 5.sp : 10.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Batal',
              style: TextStyle(fontSize: isTabletLandscape ? 7.sp : 14.sp),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog first

              // Show loading
              Get.dialog(
                Center(
                  child: Container(
                    padding: EdgeInsets.all(isTabletLandscape ? 12.w : 24.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        isTabletLandscape ? 8.r : 12.r,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: AppColors.primary),
                        SizedBox(height: isTabletLandscape ? 8.h : 16.h),
                        Text(
                          'Memproses transfer...',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 7.sp : 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                barrierDismissible: false,
              );

              try {
                // Get current toko_id
                final storage = GetStorage();
                final user = storage.read('saved_user');
                int? sourceTokoId;

                if (user != null && user is Map) {
                  sourceTokoId = user['toko_id'];
                }

                if (sourceTokoId == null) {
                  throw Exception('Toko ID tidak ditemukan');
                }

                // Call API
                final response = await ApiService.transferBahan(
                  sourceTokoId: sourceTokoId,
                  targetTokoId: targetCabang['id'],
                  bahanIds: selectedBahanIds,
                );

                // Close loading
                Get.back();

                if (response['success'] == true) {
                  // Refresh data bahan
                  controller.fetchBahan();

                  // Kembali ke halaman daftar bahan
                  Get.back();

                  // Tampilkan snackbar setelah keluar
                  Get.snackbar(
                    'Berhasil',
                    response['message'] ?? 'Transfer bahan berhasil dilakukan',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.green,
                    colorText: Colors.white,
                    duration: const Duration(seconds: 3),
                  );
                } else {
                  Get.snackbar(
                    'Gagal',
                    response['message'] ?? 'Transfer bahan gagal',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: Colors.red,
                    colorText: Colors.white,
                    duration: const Duration(seconds: 3),
                  );
                }
              } catch (e) {
                // Close loading if still open
                if (Get.isDialogOpen ?? false) {
                  Get.back();
                }

                Get.snackbar(
                  'Error',
                  'Terjadi kesalahan: ${e.toString()}',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  duration: const Duration(seconds: 3),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isTabletLandscape ? 10.w : 20.w,
                vertical: isTabletLandscape ? 6.h : 12.h,
              ),
            ),
            child: Text(
              'Transfer',
              style: TextStyle(
                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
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
