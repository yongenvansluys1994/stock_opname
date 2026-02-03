import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import 'package:stock_opname/widgets/snackbar.dart';
import '../controllers/stok_opname_controller.dart';

class StokOutView extends GetView<StokOpnameController> {
  const StokOutView({super.key});

  @override
  Widget build(BuildContext context) {
    // Reset search query when building the page (entering)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.outSearchQuery.value = '';
    });

    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);
    final searchController = TextEditingController();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(
        title: 'Ambil Bahan (OUT)',
        titleFontSize: isTabletLandscape ? 8.sp : 18.sp,
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 12.w, color: Colors.white)
            : IconThemeData(size: 22.w, color: Colors.white),
      ),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTabletLandscape ? 8.w : 12.w,
              vertical: isTabletLandscape ? 4.h : 8.h,
            ),
            child: SizedBox(
              height: isTabletLandscape ? 55.h : 45.h,
              child: Obx(() {
                return TextField(
                  controller: searchController,
                  onChanged: (value) => controller.outSearchQuery.value = value,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      size: isTabletLandscape ? 12.w : 20.w,
                      color: AppColors.iconSecondary,
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: isTabletLandscape ? 20.0 : 29.0,
                      minHeight: isTabletLandscape ? 20.0 : 28.0,
                    ),
                    suffixIcon: controller.outSearchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              size: isTabletLandscape ? 10.w : 18.w,
                              color: AppColors.iconSecondary,
                            ),
                            onPressed: () {
                              searchController.clear();
                              controller.outSearchQuery.value = '';
                            },
                          )
                        : null,
                    hintText: 'Cari Nama Barang...',
                    hintStyle: TextStyle(
                      fontSize: isTabletLandscape ? 8.sp : 14.sp,
                      color: AppColors.textHint,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: isTabletLandscape ? 8.w : 12.w,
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
                );
              }),
            ),
          ),
          Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: Obx(() {
              final items = controller.filteredOutList;
              if (items.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: isTabletLandscape ? 32.w : 48.w,
                        color: AppColors.textHint,
                      ),
                      SizedBox(height: isTabletLandscape ? 8.h : 16.h),
                      Text(
                        'Bahan tidak ditemukan',
                        style: TextStyle(
                          fontSize: isTabletLandscape ? 8.sp : 14.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: isTabletLandscape ? 6.w : 12.w,
                  vertical: isTabletLandscape ? 4.h : 8.h,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final b = items[i];
                  return Obx(() {
                    final selected = controller.outSelections[b.id] ?? 0;
                    final isSelected = selected > 0;
                    final isStokNegatif = b.stokAkhir < 0;

                    // Cek jeda pengambilan
                    final jedaInfo = b.getCekJeda();
                    final isMasihJeda = jedaInfo != null;

                    return Container(
                      margin: EdgeInsets.only(
                        bottom: isTabletLandscape ? 4.h : 6.h,
                      ),
                      padding: EdgeInsets.all(isTabletLandscape ? 3.w : 8.w),
                      decoration: BoxDecoration(
                        color: isMasihJeda
                            ? Colors.orange.shade50
                            : (isStokNegatif
                                ? Colors.red.shade50
                                : (isSelected
                                    ? Colors.blue.shade50
                                    : AppColors.surface)),
                        borderRadius: BorderRadius.circular(
                          isTabletLandscape ? 8.r : 10.r,
                        ),
                        border: Border.all(
                          color: isMasihJeda
                              ? Colors.orange
                              : (isStokNegatif
                                  ? Colors.red
                                  : (isSelected ? Colors.blue : AppColors.divider)),
                          width: isSelected || isMasihJeda ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: isTabletLandscape ? 16.w : 24.w,
                                height: isTabletLandscape ? 16.w : 24.w,
                                decoration: BoxDecoration(
                                  color: isMasihJeda
                                      ? Colors.orange.withOpacity(0.1)
                                      : AppColors.primary.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Icon(
                                  isMasihJeda
                                      ? Icons.pause_circle_outline
                                      : Icons.inventory_2_outlined,
                                  color: isMasihJeda
                                      ? Colors.orange
                                      : AppColors.primary,
                                  size: isTabletLandscape ? 8.w : 15.w,
                                ),
                              ),
                              SizedBox(width: isTabletLandscape ? 6.w : 8.w),
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            b.nama,
                                            style: TextStyle(
                                              fontSize: isTabletLandscape
                                                  ? 7.sp
                                                  : 14.sp,
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          // Tampilkan info jeda jika masih dalam masa jeda
                                          if (isMasihJeda)
                                            Container(
                                              margin: EdgeInsets.only(top: isTabletLandscape ? 2.h : 4.h),
                                              padding: EdgeInsets.symmetric(
                                                horizontal: isTabletLandscape ? 3.w : 6.w,
                                                vertical: isTabletLandscape ? 1.h : 2.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.orange.shade100,
                                                borderRadius: BorderRadius.circular(4.r),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    Icons.schedule,
                                                    size: isTabletLandscape ? 5.sp : 10.sp,
                                                    color: Colors.orange.shade700,
                                                  ),
                                                  SizedBox(width: isTabletLandscape ? 2.w : 4.w),
                                                  Text(
                                                    'Tunggu ${jedaInfo?['hariTersisa']} hari lagi',
                                                    style: TextStyle(
                                                      fontSize: isTabletLandscape ? 5.sp : 10.sp,
                                                      color: Colors.orange.shade700,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: isTabletLandscape ? 4.w : 8.w,
                                    ),
                                    Padding(
                                      padding: EdgeInsets.only(
                                        right: isTabletLandscape ? 4.w : 8.w,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            'Stok: ${b.stokAkhir} ${b.satuan}',
                                            style: TextStyle(
                                              fontSize: isTabletLandscape
                                                  ? 6.sp
                                                  : 12.sp,
                                              color: b.stokAkhir < 0
                                                  ? Colors.red
                                                  : AppColors.textSecondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            'Batas: ${b.batasHarian}',
                                            style: TextStyle(
                                              fontSize: isTabletLandscape
                                                  ? 5.sp
                                                  : 11.sp,
                                              color: Colors.orange,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                Container(
                                  padding: EdgeInsets.all(
                                    isTabletLandscape ? 2.w : 4.w,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Colors.blue,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: isTabletLandscape ? 8.sp : 14.sp,
                                  ),
                                ),
                            ],
                          ),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Minus Button
                              Container(
                                width: isTabletLandscape ? 15.w : 28.w,
                                height: isTabletLandscape ? 15.w : 28.w,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: selected > 0 && !isMasihJeda
                                        ? [
                                            Colors.red.shade400,
                                            Colors.red.shade600,
                                          ]
                                        : [
                                            Colors.grey.shade300,
                                            Colors.grey.shade400,
                                          ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: (selected > 0 && !isMasihJeda)
                                        ? () => controller.decrementOut(b.id)
                                        : null,
                                    borderRadius: BorderRadius.circular(50.r),
                                    child: Icon(
                                      Icons.remove,
                                      color: Colors.white,
                                      size: isTabletLandscape ? 8.sp : 16.sp,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: isTabletLandscape ? 8.w : 12.w),
                              // Counter Display - Clickable
                              GestureDetector(
                                onTap: isMasihJeda
                                    ? () {
                                        // Tampilkan pesan jeda
                                        SnackbarHelper.infoTop(
                                          'Masih Dalam Jeda',
                                          'Bahan ini tidak bisa diambil. Tunggu ${jedaInfo["hariTersisa"]} hari lagi.',
                                        );
                                      }
                                    : () {
                                        final textController = TextEditingController(
                                          text: selected > 0 ? '$selected' : '',
                                        );
                                        Get.dialog(
                                          AlertDialog(
                                            title: Center(
                                              child: Text(
                                                'Input Jumlah',
                                                style: TextStyle(fontSize: 16.sp),
                                              ),
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  b.nama,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16.sp,
                                                  ),
                                                ),
                                                SizedBox(height: 8.h),
                                                Text(
                                                  'Stok tersedia: ${b.stokAkhir} ${b.satuan}',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    color: b.stokAkhir < 0
                                                        ? Colors.red
                                                        : Colors.grey,
                                                    fontWeight: b.stokAkhir < 0
                                                        ? FontWeight.bold
                                                        : FontWeight.normal,
                                                  ),
                                                ),
                                          SizedBox(height: 16.h),
                                          TextField(
                                            controller: textController,
                                            autofocus: true,
                                            keyboardType: TextInputType.number,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 24.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            decoration: InputDecoration(
                                              hintText: '0',
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8.r),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Get.back(),
                                          child: Text('Batal'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            final value =
                                                int.tryParse(
                                                  textController.text.trim(),
                                                ) ??
                                                0;
                                            if (value <= 0) {
                                              SnackbarHelper.infoTop(
                                                'Jumlah Tidak Valid',
                                                'Jumlah harus lebih dari 0',
                                              );
                                            } else {
                                              controller.setOutSelection(
                                                b.id,
                                                value,
                                              );
                                              Get.back();
                                            }
                                          },
                                          child: Text('OK'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                child: Container(
                                  width: isTabletLandscape ? 30.w : 50.w,
                                  height: isTabletLandscape ? 18.h : 35.h,
                                  decoration: BoxDecoration(
                                    color: isMasihJeda ? Colors.orange.shade50 : Colors.white,
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: isMasihJeda
                                          ? Colors.orange
                                          : (isSelected
                                              ? Colors.blue
                                              : AppColors.border),
                                      width: 1.5,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$selected',
                                    style: TextStyle(
                                      fontSize: isTabletLandscape
                                          ? 10.sp
                                          : 16.sp,
                                      fontWeight: FontWeight.bold,
                                      color: isMasihJeda
                                          ? Colors.orange
                                          : (isSelected
                                              ? Colors.blue
                                              : AppColors.textSecondary),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: isTabletLandscape ? 8.w : 12.w),
                              // Plus Button
                              Container(
                                width: isTabletLandscape ? 15.w : 28.w,
                                height: isTabletLandscape ? 15.w : 28.w,
                                decoration: BoxDecoration(
                                  gradient: isMasihJeda
                                      ? null
                                      : const LinearGradient(
                                          colors: [
                                            Color(0xFF667eea),
                                            Color(0xFF764ba2),
                                          ],
                                        ),
                                  color: isMasihJeda ? Colors.grey.shade300 : null,
                                  shape: BoxShape.circle,
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: isMasihJeda
                                        ? () {
                                            // Tampilkan pesan jeda
                                            SnackbarHelper.infoTop(
                                              'Masih Dalam Jeda',
                                              'Bahan ini tidak bisa diambil. Tunggu ${jedaInfo["hariTersisa"]} hari lagi.',
                                            );
                                          }
                                        : () => controller.incrementOut(b.id),
                                    borderRadius: BorderRadius.circular(50.r),
                                    child: Icon(
                                      Icons.add,
                                      color: Colors.white,
                                      size: isTabletLandscape ? 8.sp : 16.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  });
                },
              );
            }),
          ),
          Container(
            padding: EdgeInsets.all(isTabletLandscape ? 6.w : 16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Obx(() {
              final hasSelection = controller.outSelections.isNotEmpty;
              final isLoading = controller.isSubmittingOut.value;
              return Container(
                decoration: BoxDecoration(
                  gradient: isLoading || !hasSelection
                      ? LinearGradient(
                          colors: [Colors.grey.shade300, Colors.grey.shade400],
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                        ),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: hasSelection && !isLoading
                      ? [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: hasSelection && !isLoading
                        ? () {
                            // Additional debounce protection
                            final now = DateTime.now();
                            final lastTap = controller.lastSubmitTap.value;
                            if (lastTap != null &&
                                now.difference(lastTap).inMilliseconds < 500) {
                              // Ignore tap if within 500ms of last tap
                              return;
                            }
                            controller.lastSubmitTap.value = now;
                            controller.submitOutSelections();
                          }
                        : null,
                    borderRadius: BorderRadius.circular(16.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: isTabletLandscape ? 10.h : 10.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isLoading)
                            SizedBox(
                              width: isTabletLandscape ? 12.sp : 24.sp,
                              height: isTabletLandscape ? 12.sp : 24.sp,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          else
                            Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                              size: isTabletLandscape ? 12.sp : 28.sp,
                            ),
                          SizedBox(width: isTabletLandscape ? 6.w : 12.w),
                          Text(
                            isLoading
                                ? 'Menyimpan...'
                                : hasSelection
                                ? 'Simpan ${controller.outSelections.length} Item'
                                : 'Pilih Item Terlebih Dahulu',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isTabletLandscape ? 8.sp : 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
