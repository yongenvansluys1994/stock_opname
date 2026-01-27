import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(title: 'Pengaturan', toolbarHeight: 50),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildUserCard(),
            SizedBox(height: 16.h),
            _buildTokoSection(),
            SizedBox(height: 16.h),
            _buildAppearanceSection(),
            SizedBox(height: 16.h),
            _buildAboutSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30.r,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 35.sp, color: AppColors.primary),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.userName.value,
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Text(
                      controller.userRole.value == 'owner'
                          ? '👑 Owner'
                          : controller.userRole.value == 'admin'
                          ? '⭐ Admin'
                          : '👤 Pegawai',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.white,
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
    );
  }

  Widget _buildTokoSection() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.store, color: AppColors.primary, size: 24.sp),
                SizedBox(width: 8.w),
                Text(
                  'Data Toko',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: controller.namaTokoController,
              enabled: controller.isOwner,
              maxLength: 15,
              decoration: InputDecoration(
                labelText: 'Nama Toko',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                prefixIcon: Icon(Icons.business),
                suffixIcon: !controller.isOwner
                    ? Icon(Icons.lock, color: Colors.grey)
                    : null,
                counterText: '',
                helperText: controller.isOwner ? 'Maksimal 15 karakter' : null,
              ),
              buildCounter:
                  (
                    context, {
                    required currentLength,
                    required isFocused,
                    maxLength,
                  }) {
                    return Text(
                      '$currentLength/$maxLength',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: currentLength >= (maxLength ?? 0)
                            ? Colors.red
                            : Colors.grey[600],
                      ),
                    );
                  },
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: controller.alamatController,
              enabled: controller.isOwner,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Alamat',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                prefixIcon: Icon(Icons.location_on),
                suffixIcon: !controller.isOwner
                    ? Icon(Icons.lock, color: Colors.grey)
                    : null,
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: controller.teleponController,
              enabled: controller.isOwner,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Telepon',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                prefixIcon: Icon(Icons.phone),
                suffixIcon: !controller.isOwner
                    ? Icon(Icons.lock, color: Colors.grey)
                    : null,
              ),
            ),
            if (!controller.isOwner) ...[
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.orange, size: 20.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Hanya Owner yang dapat mengubah data toko',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.orange[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (controller.isOwner) ...[
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: controller.isSavingToko.value
                      ? null
                      : () => controller.saveTokoData(),
                  icon: controller.isSavingToko.value
                      ? SizedBox(
                          width: 16.w,
                          height: 16.h,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(Icons.save),
                  label: Text(
                    controller.isSavingToko.value ? 'Menyimpan...' : 'Simpan',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAppearanceSection() {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.palette, color: AppColors.primary, size: 24.sp),
                SizedBox(width: 8.w),
                Text(
                  'Tampilan',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: controller.isDarkMode.value
                      ? Colors.grey[800]
                      : Colors.amber[100],
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  controller.isDarkMode.value
                      ? Icons.dark_mode
                      : Icons.light_mode,
                  color: controller.isDarkMode.value
                      ? Colors.amber
                      : Colors.orange,
                ),
              ),
              title: Text(
                controller.isDarkMode.value ? 'Dark Mode' : 'Light Mode',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                controller.isDarkMode.value
                    ? 'Tema gelap aktif'
                    : 'Tema terang aktif',
                style: TextStyle(fontSize: 12.sp),
              ),
              trailing: Switch(
                value: controller.isDarkMode.value,
                onChanged: (val) => controller.toggleTheme(),
                activeColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.inventory_2, size: 48.sp, color: AppColors.primary),
          SizedBox(height: 8.h),
          Text(
            'YB Stock Opname',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4.h),
          Text(
            'Version 1.0.0',
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
          ),
          SizedBox(height: 8.h),
          Text(
            '© 2025 YB Tech',
            style: TextStyle(fontSize: 10.sp, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}
