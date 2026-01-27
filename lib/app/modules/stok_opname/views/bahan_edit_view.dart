import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';
import '../controllers/stok_opname_controller.dart';
import '../models/bahan_model.dart';

class BahanEditView extends GetView<StokOpnameController> {
  final Bahan bahan;
  const BahanEditView({super.key, required this.bahan});

  @override
  Widget build(BuildContext context) {
    final isTabletLandscape = DeviceHelper.isTabletLandscape(context);

    final namaController = TextEditingController(text: bahan.nama);
    final satuanController = TextEditingController(text: bahan.satuan);
    final stokAwalController = TextEditingController(
      text: bahan.stokAwal.toString(),
    );
    final batasHarianController = TextEditingController(
      text: bahan.batasHarian.toString(),
    );
    final jedaHariController = TextEditingController(
      text: bahan.jedaHari.toString(),
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(
        title: 'Edit Bahan',
        titleFontSize: isTabletLandscape ? 8.sp : 18.sp,
        iconTheme: isTabletLandscape
            ? IconThemeData(size: 12.w, color: Colors.white)
            : IconThemeData(size: 18.w, color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isTabletLandscape ? 8.w : 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTextField(
              label: 'Nama Bahan',
              controller: namaController,
              icon: Icons.inventory_2,
              isTabletLandscape: isTabletLandscape,
            ),
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),
            _buildTextField(
              label: 'Satuan',
              controller: satuanController,
              icon: Icons.straighten,
              isTabletLandscape: isTabletLandscape,
            ),
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),

            // Stok Awal - Beda tampilan tergantung ada/tidak riwayat
            if (!bahan.hasHistory) ...[
              // JIKA BELUM ADA RIWAYAT: Bisa edit stok awal
              _buildTextField(
                label: 'Stok Awal',
                controller: stokAwalController,
                icon: Icons.inventory,
                keyboardType: TextInputType.number,
                isTabletLandscape: isTabletLandscape,
                helperText: 'Stok awal saat barang pertama kali diinput',
              ),
            ] else ...[
              // JIKA SUDAH ADA RIWAYAT: Stok awal readonly dengan tombol reset
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Stok Awal',
                        style: TextStyle(
                          fontSize: isTabletLandscape ? 7.sp : 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showResetStokDialog(
                          context,
                          isTabletLandscape,
                          bahan,
                          stokAwalController,
                        ),
                        icon: Icon(
                          Icons.refresh,
                          size: isTabletLandscape ? 8.w : 14.w,
                          color: Colors.orange,
                        ),
                        label: Text(
                          'Reset Stok',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 6.sp : 12.sp,
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                  Container(
                    padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(
                        isTabletLandscape ? 8.r : 10.r,
                      ),
                      border: Border.all(
                        color: Colors.grey.shade300,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock,
                          size: isTabletLandscape ? 10.w : 18.w,
                          color: Colors.grey.shade600,
                        ),
                        SizedBox(width: isTabletLandscape ? 8.w : 12.w),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${bahan.stokAwal} ${bahan.satuan}',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              'Terkunci - Sudah ada riwayat transaksi',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 5.sp : 10.sp,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                  Container(
                    padding: EdgeInsets.all(isTabletLandscape ? 6.w : 10.w),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(
                        isTabletLandscape ? 6.r : 8.r,
                      ),
                      border: Border.all(
                        color: Colors.orange.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: isTabletLandscape ? 8.w : 14.w,
                          color: Colors.orange.shade700,
                        ),
                        SizedBox(width: isTabletLandscape ? 6.w : 8.w),
                        Expanded(
                          child: Text(
                            'Untuk mengubah stok awal, klik tombol "Reset Stok" di atas. Ini akan menghapus riwayat transaksi.',
                            style: TextStyle(
                              fontSize: isTabletLandscape ? 5.sp : 10.sp,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: isTabletLandscape ? 4.h : 8.h),
            SizedBox(height: isTabletLandscape ? 4.h : 8.h),
            // Info Stok Akhir Saat Ini
            Container(
              padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
              decoration: BoxDecoration(
                color: bahan.stokAkhir < 0
                    ? Colors.red.shade50
                    : Colors.blue.shade50,
                borderRadius: BorderRadius.circular(isTabletLandscape ? 6.r : 10.r),
                border: Border.all(
                  color: bahan.stokAkhir < 0
                      ? Colors.red.shade200
                      : Colors.blue.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: bahan.stokAkhir < 0
                        ? Colors.red
                        : AppColors.primary,
                    size: isTabletLandscape ? 10.w : 18.w,
                  ),
                  SizedBox(width: isTabletLandscape ? 6.w : 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Stok Akhir Saat Ini',
                          style: TextStyle(
                            fontSize: isTabletLandscape ? 6.sp : 11.sp,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: isTabletLandscape ? 2.h : 4.h),
                        Row(
                          children: [
                            Text(
                              '${bahan.stokAkhir}',
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 9.sp : 18.sp,
                                fontWeight: FontWeight.bold,
                                color: bahan.stokAkhir < 0
                                    ? Colors.red
                                    : AppColors.primary,
                              ),
                            ),
                            SizedBox(width: isTabletLandscape ? 4.w : 8.w),
                            Text(
                              bahan.satuan,
                              style: TextStyle(
                                fontSize: isTabletLandscape ? 6.sp : 12.sp,
                                color: Colors.grey.shade700,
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
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),
            _buildTextField(
              label: 'Batas Harian',
              controller: batasHarianController,
              icon: Icons.warning_amber,
              keyboardType: TextInputType.number,
              isTabletLandscape: isTabletLandscape,
            ),
            SizedBox(height: isTabletLandscape ? 8.h : 16.h),
            _buildTextField(
              label: 'Jeda Pengambilan (Hari)',
              controller: jedaHariController,
              icon: Icons.event_available,
              keyboardType: TextInputType.number,
              isTabletLandscape: isTabletLandscape,
              helperText: '0 = Tanpa jeda (boleh ambil kapan saja). Contoh: 2 = Pegawai harus tunggu 2 hari',
            ),
            SizedBox(height: isTabletLandscape ? 16.h : 32.h),
            Container(
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(
                  isTabletLandscape ? 8.r : 12.r,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    if (namaController.text.isEmpty) {
                      Get.snackbar('Error', 'Nama bahan harus diisi');
                      return;
                    }
                    if (satuanController.text.isEmpty) {
                      Get.snackbar('Error', 'Satuan harus diisi');
                      return;
                    }

                    final stokAwal =
                        int.tryParse(stokAwalController.text) ?? 0;
                    final batasHarian =
                        int.tryParse(batasHarianController.text) ?? 0;
                    final jedaHari =
                        int.tryParse(jedaHariController.text) ?? 0;

                    // Validasi stok awal HANYA jika belum ada riwayat
                    if (!bahan.hasHistory) {
                      if (stokAwal < 0) {
                        Get.snackbar('Error', 'Stok awal tidak boleh negatif');
                        return;
                      }
                    }

                    if (batasHarian <= 0) {
                      Get.snackbar('Error', 'Batas harian harus lebih dari 0');
                      return;
                    }
                    if (jedaHari < 0) {
                      Get.snackbar('Error', 'Jeda pengambilan tidak boleh negatif');
                      return;
                    }

                    await controller.editBahan(
                      id: bahan.id,
                      nama: namaController.text,
                      satuan: satuanController.text,
                      // HANYA kirim stokAwal jika belum ada riwayat
                      stokAwal: !bahan.hasHistory ? stokAwal : null,
                      batasHarian: batasHarian,
                      jedaHari: jedaHari,
                    );
                  },
                  borderRadius: BorderRadius.circular(
                    isTabletLandscape ? 8.r : 12.r,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: isTabletLandscape ? 8.h : 16.h,
                    ),
                    child: Center(
                      child: Text(
                        'Update Bahan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTabletLandscape ? 8.sp : 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetStokDialog(
    BuildContext context,
    bool isTabletLandscape,
    Bahan bahan,
    TextEditingController stokAwalController,
  ) {
    final TextEditingController newStokController = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: isTabletLandscape ? 10.sp : 24.sp,
            ),
            SizedBox(width: isTabletLandscape ? 6.w : 12.w),
            Expanded(
              child: Text(
                'Reset Stok',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 8.sp : 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Colors.orange,
                          size: isTabletLandscape ? 8.sp : 16.sp,
                        ),
                        SizedBox(width: isTabletLandscape ? 4.w : 8.w),
                        Expanded(
                          child: Text(
                            'Anda akan me-reset stok untuk:',
                            style: TextStyle(
                              fontSize: isTabletLandscape ? 6.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.orange.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: isTabletLandscape ? 4.h : 8.h),
                    Text(
                      bahan.nama,
                      style: TextStyle(
                        fontSize: isTabletLandscape ? 8.sp : 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: isTabletLandscape ? 8.h : 16.h),
              Text(
                'Aksi yang akan dilakukan:',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 6.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 8.h),
              _buildResetAction(
                icon: Icons.edit,
                label: 'Stok awal diubah ke nilai baru',
                isTabletLandscape: isTabletLandscape,
              ),
              _buildResetAction(
                icon: Icons.checkroom,
                label: 'Stok akhir disesuaikan dengan stok awal baru',
                isTabletLandscape: isTabletLandscape,
              ),
              _buildResetAction(
                icon: Icons.delete_forever,
                label: 'SEMUA riwayat transaksi akan DIHAPUS',
                isTabletLandscape: isTabletLandscape,
                isDanger: true,
              ),
              SizedBox(height: isTabletLandscape ? 12.h : 24.h),
              Text(
                'Stok Baru:',
                style: TextStyle(
                  fontSize: isTabletLandscape ? 6.sp : 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 4.h : 8.h),
              TextField(
                controller: newStokController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Masukkan stok awal baru',
                  prefixIcon: Icon(Icons.inventory),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(),
                ),
                style: TextStyle(
                  fontSize: isTabletLandscape ? 7.sp : 14.sp,
                ),
              ),
              SizedBox(height: isTabletLandscape ? 8.h : 16.h),
              Container(
                padding: EdgeInsets.all(isTabletLandscape ? 6.w : 12.w),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: isTabletLandscape ? 8.sp : 16.sp,
                    ),
                    SizedBox(width: isTabletLandscape ? 6.w : 8.w),
                    Expanded(
                      child: Text(
                        '⚠️ Tindakan ini TIDAK DAPAT dibatalkan!',
                        style: TextStyle(
                          fontSize: isTabletLandscape ? 6.sp : 11.sp,
                          color: Colors.red.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Batal',
              style: TextStyle(
                fontSize: isTabletLandscape ? 7.sp : 14.sp,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStok = int.tryParse(newStokController.text) ?? 0;

              if (newStok < 0) {
                Get.snackbar(
                  'Error',
                  'Stok tidak boleh negatif',
                  snackPosition: SnackPosition.TOP,
                );
                return;
              }

              // Close dialog
              Get.back();

              // Update controller value
              stokAwalController.text = newStok.toString();

              // Show loading
              Get.dialog(
                Center(
                  child: CircularProgressIndicator(),
                ),
                barrierDismissible: false,
              );

              // Call editBahan
              await controller.editBahan(
                id: bahan.id,
                nama: bahan.nama,
                satuan: bahan.satuan,
                stokAwal: newStok,
                batasHarian: bahan.batasHarian,
              );

              // Close loading
              Get.back();

              // Show success and go back
              Get.snackbar(
                'Berhasil',
                'Stok berhasil di-reset. Riwayat transaksi telah dihapus.',
                snackPosition: SnackPosition.TOP,
              );
              Get.back(); // Close edit page
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: Text(
              'Ya, Reset Stok',
              style: TextStyle(
                fontSize: isTabletLandscape ? 7.sp : 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildResetAction({
    required IconData icon,
    required String label,
    required bool isTabletLandscape,
    bool isDanger = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isTabletLandscape ? 3.h : 6.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: isTabletLandscape ? 7.sp : 14.sp,
            color: isDanger ? Colors.red.shade700 : Colors.grey.shade700,
          ),
          SizedBox(width: isTabletLandscape ? 6.w : 10.w),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: isTabletLandscape ? 6.sp : 12.sp,
                color: isDanger ? Colors.red.shade800 : Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    required bool isTabletLandscape,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTabletLandscape ? 7.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: isTabletLandscape ? 4.h : 8.h),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(fontSize: isTabletLandscape ? 7.sp : 14.sp),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: isTabletLandscape ? 10.w : 20.w),
            filled: true,
            fillColor: AppColors.surface,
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
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: isTabletLandscape ? 8.w : 16.w,
              vertical: isTabletLandscape ? 6.h : 12.h,
            ),
            helperText: helperText,
            helperStyle: TextStyle(
              fontSize: isTabletLandscape ? 6.sp : 11.sp,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        if (helperText != null)
          SizedBox(height: isTabletLandscape ? 2.h : 4.h),
      ],
    );
  }
}
