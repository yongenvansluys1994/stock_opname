import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import '../controllers/stok_opname_controller.dart';

class BahanAddView extends GetView<StokOpnameController> {
  const BahanAddView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);

    final namaController = TextEditingController();
    final satuanController = TextEditingController();
    final stokAwalController = TextEditingController();
    final batasHarianController = TextEditingController();
    final jedaHariController = TextEditingController(text: '0');

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(
        title: 'Tambah Bahan Baru',
        titleFontSize: isTabletLandscape ? 8.sp : 18.sp,
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 12.w, color: Colors.white)
            : IconThemeData(size: 18.w, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isTabletLandscape ? 10.w : 16.w),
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
              // Header
              Container(
                padding: EdgeInsets.all(isTabletLandscape ? 8.w : 10.w),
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
                      'Form Bahan Baru',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isTabletLandscape ? 10.sp : 20.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isTabletLandscape ? 12.h : 10.h),

              // Nama Bahan
              Text(
                'Nama Bahan',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 4.h),
              TextField(
                controller: namaController,
                decoration: InputDecoration(
                  hintText: 'Contoh: Daging Sapi',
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
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.inventory_2_rounded,
                    color: Colors.blue.shade700,
                    size: isTabletLandscape ? 12.sp : 24.sp,
                  ),
                ),
                style: TextStyle(fontSize: isTabletLandscape ? 8.sp : 16.sp),
              ),
              SizedBox(height: isTabletLandscape ? 8.h : 16.h),

              // Satuan
              Text(
                'Satuan',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 4.h),
              TextField(
                controller: satuanController,
                decoration: InputDecoration(
                  hintText: 'Contoh: kg, liter, pcs',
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
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.scale_rounded,
                    color: Colors.blue.shade700,
                    size: isTabletLandscape ? 12.sp : 24.sp,
                  ),
                ),
                style: TextStyle(fontSize: isTabletLandscape ? 8.sp : 16.sp),
              ),
              SizedBox(height: isTabletLandscape ? 8.h : 16.h),

              // Stok Awal
              Text(
                'Stok Awal',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 4.h),
              TextField(
                controller: stokAwalController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Masukkan jumlah stok awal',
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
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.inventory,
                    color: Colors.blue.shade700,
                    size: isTabletLandscape ? 12.sp : 24.sp,
                  ),
                ),
                style: TextStyle(fontSize: isTabletLandscape ? 8.sp : 16.sp),
              ),
              SizedBox(height: isTabletLandscape ? 8.h : 16.h),

              // Batas Harian
              Text(
                'Batas Harian',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 4.h),
              TextField(
                controller: batasHarianController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: 'Maksimal pengambilan per hari',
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
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange.shade700,
                    size: isTabletLandscape ? 12.sp : 24.sp,
                  ),
                ),
                style: TextStyle(fontSize: isTabletLandscape ? 8.sp : 16.sp),
              ),
              SizedBox(height: isTabletLandscape ? 12.h : 24.h),

              // Jeda Pengambilan
              Text(
                'Jeda Pengambilan (Hari)',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 4.h),
              TextField(
                controller: jedaHariController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  hintText: '0 = Tanpa jeda (boleh ambil kapan saja)',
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
                  filled: true,
                  fillColor: Colors.white,
                  prefixIcon: Icon(
                    Icons.event_available,
                    color: Colors.purple.shade700,
                    size: isTabletLandscape ? 12.sp : 24.sp,
                  ),
                  helperText: 'Contoh: 2 = Pegawai harus tunggu 2 hari sebelum bisa ambil lagi',
                  helperStyle: TextStyle(
                    fontSize: isTabletLandscape ? 6.sp : 11.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
                style: TextStyle(fontSize: isTabletLandscape ? 8.sp : 16.sp),
              ),
              SizedBox(height: isTabletLandscape ? 12.h : 24.h),

              // Info Box
              Container(
                padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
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
                        'Batas harian adalah jumlah maksimal bahan yang bisa diambil per hari',
                        style: TextStyle(
                          fontSize: isTabletLandscape ? 6.sp : 12.sp,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isTabletLandscape ? 12.h : 24.h),

              // Submit Button
              Obx(() {
                final isLoading = controller.isAddingBahan.value;
                return Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isLoading
                          ? [Colors.grey, Colors.grey.shade400]
                          : [const Color(0xFF11998e), const Color(0xFF38ef7d)],
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: isLoading ? Colors.grey.withOpacity(0.2) : Colors.green.withOpacity(0.4),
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
                          : () {
                      final nama = namaController.text.trim();
                      final satuan = satuanController.text.trim();
                      final stokAwal =
                          int.tryParse(stokAwalController.text.trim()) ?? 0;
                      final batasHarian =
                          int.tryParse(batasHarianController.text.trim()) ?? 0;
                      final jedaHari =
                          int.tryParse(jedaHariController.text.trim()) ?? 0;

                      if (nama.isEmpty) {
                        Get.snackbar('Error', 'Nama bahan harus diisi');
                        return;
                      }

                      if (satuan.isEmpty) {
                        Get.snackbar('Error', 'Satuan harus diisi');
                        return;
                      }

                      if (stokAwal < 0) {
                        Get.snackbar('Error', 'Stok awal tidak boleh negatif');
                        return;
                      }

                      if (batasHarian <= 0) {
                        Get.snackbar(
                          'Error',
                          'Batas harian harus lebih dari 0',
                        );
                        return;
                      }

                      if (jedaHari < 0) {
                        Get.snackbar(
                          'Error',
                          'Jeda pengambilan tidak boleh negatif',
                        );
                        return;
                      }

                      controller.addBahan(
                        nama: nama,
                        satuan: satuan,
                        stokAwal: stokAwal,
                        batasHarian: batasHarian,
                        jedaHari: jedaHari,
                      );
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
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
                              isLoading ? 'Menyimpan...' : 'Simpan Bahan Baru',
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
        ),
      ),
    );
  }
}
