import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/trial_helper.dart';
import '../controllers/license_controller.dart';

class LicenseView extends GetView<LicenseController> {
  const LicenseView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(title: 'Lisensi', toolbarHeight: 50),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.all(16.w),
          children: [
            // Status Card
            _buildStatusCard(),
            SizedBox(height: 20.h),

            // Device Info
            _buildInfoCard('Device ID', controller.deviceId.value),
            SizedBox(height: 12.h),
            _buildInfoCard('Nama User', controller.userName.value),
            SizedBox(height: 12.h),
            _buildInfoCard(
              'Role Saat Ini',
              _getRoleLabel(controller.currentRole.value),
            ),
            SizedBox(height: 12.h),
            _buildLicenseStatusInfo(),

            SizedBox(height: 24.h),

            // Token Activation Section
            if (controller.canActivate) ...[
              Text(
                'Aktivasi License Key',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Masukkan license key untuk upgrade akun Anda menjadi Owner dan mendapatkan akses Pro penuh.',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 16.h),
              ElevatedButton.icon(
                onPressed: controller.isLoading.value
                    ? null
                    : () => _showActivateDialog(context),
                icon: Icon(Icons.vpn_key),
                label: Text('Aktivasi License'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              ),
            ] else ...[
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 32.sp),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Lisensi Aktif',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Anda sudah memiliki akses Owner penuh',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.green.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Reset License Button
            SizedBox(height: 24.h),
            OutlinedButton.icon(
              onPressed: controller.isLoading.value
                  ? null
                  : () => _showResetConfirmationDialog(context),
              icon: Icon(Icons.refresh, color: Colors.red),
              label: Text('Reset Lisensi', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.red),
                padding: EdgeInsets.symmetric(vertical: 14.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),

            // Debug Testing Buttons (DEVELOPMENT ONLY)
            // if (controller.currentRole.value != 'owner') ...[
            //   SizedBox(height: 32.h),
            //   Divider(),
            //   SizedBox(height: 12.h),
            //   Text(
            //     '🧪 Testing Controls',
            //     style: TextStyle(
            //       fontSize: 14.sp,
            //       fontWeight: FontWeight.bold,
            //       color: Colors.grey[700],
            //     ),
            //   ),
            //   SizedBox(height: 12.h),
            //   Wrap(
            //     spacing: 8.w,
            //     runSpacing: 8.h,
            //     children: [
            //       ElevatedButton(
            //         onPressed: () {
            //           TrialHelper.setupTrialDataForTesting();
            //           controller.onInit();
            //           Get.back();
            //           Get.offAllNamed('/stok-opname');
            //         },
            //         style: ElevatedButton.styleFrom(
            //           backgroundColor: Colors.blue,
            //           foregroundColor: Colors.white,
            //         ),
            //         child: Text(
            //           'Trial 14 Hari',
            //           style: TextStyle(fontSize: 11.sp),
            //         ),
            //       ),
            //       ElevatedButton(
            //         onPressed: () {
            //           TrialHelper.setTrialWarningForTesting();
            //           controller.onInit();
            //           Get.back();
            //           Get.offAllNamed('/stok-opname');
            //         },
            //         style: ElevatedButton.styleFrom(
            //           backgroundColor: Colors.orange,
            //           foregroundColor: Colors.white,
            //         ),
            //         child: Text(
            //           'Trial 2 Hari',
            //           style: TextStyle(fontSize: 11.sp),
            //         ),
            //       ),
            //       ElevatedButton(
            //         onPressed: () {
            //           TrialHelper.setTrialExpiredForTesting();
            //           controller.onInit();
            //           Get.back();
            //           Get.offAllNamed('/stok-opname');
            //         },
            //         style: ElevatedButton.styleFrom(
            //           backgroundColor: Colors.red,
            //           foregroundColor: Colors.white,
            //         ),
            //         child: Text(
            //           'Trial Expired',
            //           style: TextStyle(fontSize: 11.sp),
            //         ),
            //       ),
            //     ],
            //   ),
            // ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard() {
    final isPro = controller.isPro;
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPro
              ? [Colors.green.shade400, Colors.green.shade600]
              : [Colors.orange.shade400, Colors.orange.shade600],
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isPro ? Icons.workspace_premium : Icons.schedule,
            color: Colors.white,
            size: 40.sp,
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPro
                      ? 'Lisensi Owner'
                      : 'Role: ${_getRoleLabel(controller.currentRole.value)}',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  isPro
                      ? 'Akses penuh ke semua fitur'
                      : 'Upgrade ke Owner untuk akses penuh',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLicenseStatusInfo() {
    final storage = GetStorage();
    final user = storage.read('saved_user');

    String licenseStatus = 'Tidak ada';
    Color statusColor = Colors.red;
    IconData statusIcon = Icons.cancel;

    if (user != null && user is Map) {
      final licenseToken = user['license_token'];

      if (licenseToken != null && licenseToken.toString().trim().isNotEmpty) {
        licenseStatus = 'Aktif';
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
      } else {
        licenseStatus = 'Belum diaktifkan';
        statusColor = Colors.orange;
        statusIcon = Icons.warning;
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Status License Token',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 16.sp),
              SizedBox(width: 4.w),
              Text(
                licenseStatus,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'owner':
        return '👑 Owner';
      case 'admin':
        return '⭐ Admin';
      case 'pegawai':
        return '👤 Pegawai';
      default:
        return '👤 User';
    }
  }

  void _showActivateDialog(BuildContext context) {
    final licenseKeyController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: Text('Aktivasi License'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: licenseKeyController,
              decoration: InputDecoration(
                labelText: 'License Key',
                hintText: 'Contoh: TEST-PRO-1234-5678',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                prefixIcon: Icon(Icons.vpn_key),
              ),
              maxLines: 1,
            ),
            SizedBox(height: 12.h),
            Text(
              'License key yang valid akan mengupgrade akun Anda menjadi Owner dengan akses Pro.',
              style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary),
            ),
            TextButton(onPressed: () => Get.back(), child: Text('Batal')),
            Obx(
              () => ElevatedButton(
                onPressed: controller.isLoading.value
                    ? null
                    : () {
                        Get.back();
                        controller.activateToken(licenseKeyController.text);
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: controller.isLoading.value
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text('Aktivasi'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetConfirmationDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 28.sp,
            ),
            SizedBox(width: 8.w),
            Text('Konfirmasi Reset'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin mereset lisensi?',
              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12.h),
            Text(
              'Tindakan ini akan:',
              style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 8.h),
            _buildResetPoint('Menghapus license key dan token'),
            _buildResetPoint('Mereset plan lisensi menjadi unknown'),
            _buildResetPoint('Mengubah status menjadi trial expired'),
            _buildResetPoint('Downgrade role menjadi Admin'),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.red, size: 16.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Anda perlu aktivasi ulang untuk menggunakan fitur Pro',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isLoading.value
                  ? null
                  : () {
                      Get.back();
                      controller.resetLicense();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: controller.isLoading.value
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text('Ya, Reset'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResetPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
