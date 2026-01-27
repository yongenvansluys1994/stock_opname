import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:stock_opname/app/core/app_colors.dart';
import 'package:stock_opname/app/core/app_theme.dart';

import 'package:stock_opname/app/modules/stok_opname/models/laporan_model.dart';
import '../controllers/laporan_controller.dart';

class LaporanView extends GetView<LaporanController> {
  const LaporanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'Laporan Stok',
        toolbarHeight: 50,
        actions: [
          TextButton.icon(
            onPressed: controller.exportToExcel,
            icon: Icon(
              Icons.file_download,
              color: Colors.white,
              size: 20.sp,
            ),
            label: Text(
              'Export Excel',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return Center(child: CircularProgressIndicator());
        }

        final data = controller.laporanData.value;
        if (data == null) {
          return Center(child: Text('Tidak ada data'));
        }

        return RefreshIndicator(
          onRefresh: () => controller.fetchLaporan(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildDateSelector(),
                _buildSummaryCards(data.summary),
                _buildDataTable(data.data),
              ],
            ),
          ),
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
            if (controller.isToday) ...[
              SizedBox(height: 8.h),
              ElevatedButton(
                onPressed: controller.today,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                child: Text('Hari Ini'),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildSummaryCards(LaporanSummary summary) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Expanded(
            child: _summaryCard(
              'Total Bahan',
              '${summary.totalBahan}',
              Icons.inventory,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _summaryCard(
              'Masuk',
              '${summary.totalMasuk}',
              Icons.arrow_downward,
              Colors.green,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _summaryCard(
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

  Widget _summaryCard(
    String title,
    String value,
    IconData icon, [
    Color? color,
  ]) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color ?? AppColors.primary, size: 24.sp),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: color ?? AppColors.primary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDataTable(List<LaporanItem> items) {
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(32.w),
        child: Center(
          child: Text(
            'Tidak ada data untuk tanggal ini',
            style: TextStyle(color: Colors.grey, fontSize: 14.sp),
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: MaterialStateProperty.resolveWith(
            (states) => AppColors.primary.withOpacity(0.1),
          ),
          columnSpacing: 16,
          horizontalMargin: 12,
          dataRowHeight: 48,
          columns: [
            DataColumn(
              label: SizedBox(
                width: 80.w,
                child: Text(
                  'Nama Bahan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11.sp,
                  ),
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'Stok \nAwal',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                'Masuk',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                'Keluar',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                'Stok \nAkhir',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
              ),
              numeric: true,
            ),
            DataColumn(
              label: Text(
                'Satuan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.sp),
              ),
            ),
          ],
          rows: items.map((item) {
            return DataRow(
              cells: [
                DataCell(
                  SizedBox(
                    width: 80.w,
                    child: Text(
                      item.nama,
                      style: TextStyle(fontSize: 11.sp),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${item.stokAwalHari}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: item.stokAwalHari < 0 ? Colors.red : null,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '${item.masuk}',
                    style: TextStyle(color: Colors.green, fontSize: 11.sp),
                  ),
                ),
                DataCell(
                  Text(
                    '${item.keluar}',
                    style: TextStyle(color: Colors.orange, fontSize: 11.sp),
                  ),
                ),
                DataCell(
                  Text(
                    '${item.stokAkhir}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11.sp,
                      color: item.stokAkhir < 0 ? Colors.red : null,
                    ),
                  ),
                ),
                DataCell(Text(item.satuan, style: TextStyle(fontSize: 11.sp))),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
