import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import '../controllers/stok_opname_controller.dart';
import '../models/bahan_model.dart';

class StokInView extends StatefulWidget {
  const StokInView({super.key});

  @override
  State<StokInView> createState() => _StokInViewState();
}

class _StokInViewState extends State<StokInView> {
  final controller = Get.find<StokOpnameController>();
  final bahanRx = 0.obs; // selected index
  final jumlahController = TextEditingController();
  final ketController = TextEditingController();

  @override
  void dispose() {
    jumlahController.dispose();
    ketController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(
        title: 'Tambah Stok (IN)',
        titleFontSize: isTabletLandscape ? 8.sp : 18.sp,
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 12.w, color: Colors.white)
            : IconThemeData(size: 22.w, color: Colors.white),
      ),
      body: Obx(() {
        final items = controller.bahanList;
        if (items.isEmpty) {
          return const Center(child: Text('Belum ada data bahan'));
        }
        final selectedIndex = bahanRx.value.clamp(0, items.length - 1);
        Bahan selected = items[selectedIndex];

        return Padding(
          padding: EdgeInsets.all(isTabletLandscape ? 6.w : 16.w),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.white, Colors.blue.shade50],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(isTabletLandscape ? 10.w : 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Section
                        Container(
                          padding: EdgeInsets.all(
                            isTabletLandscape ? 8.w : 10.w,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                            ),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_box_rounded,
                                color: Colors.white,
                                size: isTabletLandscape ? 16.sp : 32.sp,
                              ),
                              SizedBox(width: isTabletLandscape ? 6.w : 12.w),
                              Text(
                                'Tambah Stok Barang',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isTabletLandscape ? 10.sp : 20.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 12.h : 24.h),
                        // Pilih Bahan
                        Text(
                          'Pilih Bahan',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 7.sp : 14.sp,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isTabletLandscape ? 6.w : 12.w,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: Colors.blue.shade200,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButton<int>(
                            value: selectedIndex,
                            isExpanded: true,
                            underline: const SizedBox(),
                            icon: Icon(
                              Icons.arrow_drop_down_circle,
                              color: Colors.blue.shade700,
                            ),
                            items: List.generate(
                              items.length,
                              (i) => DropdownMenuItem(
                                value: i,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.inventory_2_rounded,
                                      size: isTabletLandscape ? 10.sp : 20.sp,
                                      color: Colors.blue.shade700,
                                    ),
                                    SizedBox(
                                      width: isTabletLandscape ? 4.w : 8.w,
                                    ),
                                    Text(
                                      items[i].nama,
                                      style: TextStyle(
                                        fontSize: isTabletLandscape
                                            ? 8.sp
                                            : 16.sp,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            onChanged: (v) {
                              if (v != null) bahanRx.value = v;
                            },
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 8.h : 16.h),
                        // Info Card
                        Container(
                          padding: EdgeInsets.all(
                            isTabletLandscape ? 6.w : 12.w,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade700,
                                size: isTabletLandscape ? 10.sp : 20.sp,
                              ),
                              SizedBox(width: isTabletLandscape ? 4.w : 8.w),
                              Expanded(
                                child: Text(
                                  'Stok saat ini: ${selected.stokAkhir} ${selected.satuan}',
                                  style: TextStyle(
                                    fontSize: isTabletLandscape ? 6.sp : 13.sp,
                                    color: Colors.blue.shade900,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 12.h : 20.h),
                        // Jumlah Masuk
                        Text(
                          'Jumlah Masuk',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 7.sp : 14.sp,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: jumlahController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: TextStyle(
                              fontSize: isTabletLandscape ? 8.sp : 18.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide(
                                  color: Colors.blue.shade200,
                                  width: 2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide(
                                  color: Colors.blue.shade200,
                                  width: 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFF667eea),
                                  width: 2,
                                ),
                              ),
                              hintText: 'Masukkan jumlah',
                              prefixIcon: Icon(
                                Icons.add_circle_outline,
                                color: Colors.blue.shade700,
                                size: isTabletLandscape ? 12.sp : 24.sp,
                              ),
                              suffixText: selected.satuan,
                              suffixStyle: TextStyle(
                                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                                color: Colors.blue.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 12.h : 20.h),
                        // Keterangan
                        Text(
                          'Keterangan (Opsional)',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 7.sp : 14.sp,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: ketController,
                            maxLines: 3,
                            style: TextStyle(
                              fontSize: isTabletLandscape ? 7.sp : 14.sp,
                            ),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: Color(0xFF667eea),
                                  width: 2,
                                ),
                              ),
                              hintText: 'Mis: Restock dari supplier X',
                              prefixIcon: Icon(
                                Icons.notes_rounded,
                                color: Colors.grey.shade600,
                                size: isTabletLandscape ? 12.sp : 24.sp,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: isTabletLandscape ? 8.h : 16.h),
              // Save Button
              Obx(() {
                final isLoading = controller.isTambahStok.value;
                return Container(
                  decoration: BoxDecoration(
                    gradient: isLoading
                        ? LinearGradient(
                            colors: [
                              Colors.grey.shade400,
                              Colors.grey.shade500,
                            ],
                          )
                        : const LinearGradient(
                            colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
                          ),
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: isLoading
                            ? Colors.grey.withOpacity(0.2)
                            : Colors.green.withOpacity(0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isLoading
                          ? null
                          : () async {
                              final jumlah =
                                  int.tryParse(jumlahController.text.trim()) ??
                                  0;
                              final ket = ketController.text.trim().isEmpty
                                  ? null
                                  : ketController.text.trim();
                              if (jumlah <= 0) {
                                Get.snackbar(
                                  'Input tidak valid',
                                  'Jumlah harus lebih dari 0',
                                );
                                return;
                              }
                              final success = await controller.tambahStok(
                                selected.id,
                                jumlah,
                                ket,
                              );
                              if (success) {
                                // Reset form input saja, pilihan bahan tetap
                                jumlahController.clear();
                                ketController.clear();
                                // bahanRx.value tetap di pilihan sebelumnya
                              }
                            },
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
                              isLoading ? 'Menyimpan...' : 'Simpan Stok Masuk',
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
            ],
          ),
        );
      }),
    );
  }
}
