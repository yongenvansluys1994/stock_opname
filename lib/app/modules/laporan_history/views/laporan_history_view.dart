import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stock_opname/app/core/app_colors.dart';
import 'package:stock_opname/app/core/app_theme.dart';

import 'package:stock_opname/app/modules/stok_opname/models/history_model.dart';
import '../controllers/laporan_history_controller.dart';

class LaporanHistoryView extends GetView<LaporanHistoryController> {
  const LaporanHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(title: 'Riwayat Opname', toolbarHeight: 50),
      body: Obx(() {
        if (controller.loading.value) {
          return Center(child: CircularProgressIndicator());
        }

        final data = controller.historyData.value;
        if (data == null) {
          return Center(child: Text('Tidak ada data'));
        }

        return Column(
          children: [
            _buildDateSelector(),
            _buildSummaryCards(data.summary),
            Expanded(child: _buildHistoryList(data.data)),
          ],
        );
      }),
    );
  }

  Widget _buildDateSelector() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      child: Obx(() {
        final displayDate = DateFormat(
          'dd MMMM yyyy',
        ).format(controller.selectedDate.value);

        final today = DateTime.now();
        final isToday =
            controller.selectedDate.value.year == today.year &&
            controller.selectedDate.value.month == today.month &&
            controller.selectedDate.value.day == today.day;

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: controller.previousDay,
                ),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: Get.context!,
                      initialDate: controller.selectedDate.value,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      controller.changeDate(picked);
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          displayDate,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.arrow_forward_ios,
                    color: isToday ? Colors.white38 : Colors.white,
                  ),
                  onPressed: isToday ? null : controller.nextDay,
                ),
              ],
            ),
            if (isToday) ...[
              SizedBox(height: 8.h),
              Text(
                'Hari Ini',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ] else ...[
              SizedBox(height: 8.h),
              ElevatedButton.icon(
                onPressed: controller.today,
                icon: Icon(Icons.today, size: 16.sp),
                label: Text(
                  'Lihat Hari Ini',
                  style: TextStyle(fontSize: 12.sp),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildSummaryCards(HistorySummary summary) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _compactSummaryItem(
              'Total',
              '${summary.totalTransaksi}',
              Icons.receipt_long,
              AppColors.primary,
            ),
          ),
          Container(height: 30.h, width: 1, color: Colors.grey.shade300),
          Expanded(
            child: _compactSummaryItem(
              'Masuk',
              '${summary.totalMasuk}',
              Icons.arrow_downward,
              Colors.green,
            ),
          ),
          Container(height: 30.h, width: 1, color: Colors.grey.shade300),
          Expanded(
            child: _compactSummaryItem(
              'Keluar',
              '${summary.totalKeluar}',
              Icons.arrow_upward,
              Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactSummaryItem(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 18.sp),
        SizedBox(width: 6.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 9.sp,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHistoryList(List<HistoryItem> items) {
    if (items.isEmpty) {
      // Check if viewing yesterday's date
      final today = DateTime.now();
      final isYesterday =
          controller.selectedDate.value.year == today.year &&
          controller.selectedDate.value.month == today.month &&
          controller.selectedDate.value.day == today.day - 1;

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64.sp,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16.h),
            Text(
              'Tidak ada transaksi',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              DateFormat('dd MMMM yyyy').format(controller.selectedDate.value),
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
            ),
            if (isYesterday) ...[
              SizedBox(height: 16.h),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 40.w),
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade700,
                      size: 20.sp,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Klik panah kanan untuk melihat transaksi hari ini',
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isIn = item.jenis == 'in';

        // Parse datetime and convert to local timezone
        String timeStr = '--:--';
        try {
          // createdAt format: "2025-12-14T01:23:24.000000Z" or "2025-12-14 01:23:24"
          DateTime dateTime = DateTime.parse(item.createdAt);

          // If it's UTC (contains 'Z'), convert to local time
          if (item.createdAt.endsWith('Z')) {
            dateTime = dateTime.toLocal();
          }

          timeStr = DateFormat('HH:mm').format(dateTime);
        } catch (e) {
          print('Error parsing createdAt: ${item.createdAt}, error: $e');
          // Fallback: try to extract time manually
          if (item.createdAt.contains('T')) {
            final parts = item.createdAt.split('T');
            if (parts.length > 1) {
              timeStr = parts[1].substring(0, 5);
            }
          } else if (item.createdAt.contains(' ')) {
            final parts = item.createdAt.split(' ');
            if (parts.length > 1) {
              timeStr = parts[1].substring(0, 5);
            }
          }
        }

        return GestureDetector(
          onLongPress: () {
            // Show delete bottom sheet (only for owner)
            if (controller.isOwner) {
              _showDeleteBottomSheet(context, item);
            } else {
              Get.snackbar(
                'Akses Ditolak',
                'Hanya Owner yang bisa menghapus riwayat',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.orange.shade100,
                colorText: Colors.orange.shade900,
                duration: Duration(seconds: 2),
              );
            }
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isIn ? Colors.green.shade200 : Colors.orange.shade200,
                width: 2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: (isIn ? Colors.green : Colors.orange).withOpacity(
                          0.1,
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        isIn ? Icons.arrow_downward : Icons.arrow_upward,
                        color: isIn ? Colors.green : Colors.orange,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.bahanNama,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            '${item.jumlah} ${item.satuan}',
                            style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: isIn ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: isIn ? Colors.green : Colors.orange,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          isIn ? 'MASUK' : 'KELUAR',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        timeStr,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (item.keterangan.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    item.keterangan,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey[700],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(Icons.person, size: 14.sp, color: Colors.grey[600]),
                  SizedBox(width: 4.w),
                  Text(
                    item.userName,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          ),
        );
      },
    );
  }

  void _showDeleteBottomSheet(BuildContext context, HistoryItem item) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 12.h),
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 16.h),
              // Header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.primary,
                      size: 24.sp,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      'Opsi Riwayat',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8.h),
              // Info
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(
                  item.bahanNama,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
              // Delete button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back(); // Close bottom sheet
                      controller.deleteHistoryItem(item.id, item.bahanNama);
                    },
                    icon: Icon(Icons.delete_forever, size: 20.sp),
                    label: Text(
                      'Hapus Transaksi',
                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              // Cancel button
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Get.back(),
                    child: Text(
                      'Batal',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }
}
