import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../controllers/login_controller.dart';

class LoginView extends StatelessWidget {
  final LoginController controller = Get.put(LoginController());

  LoginView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: _buildNormalLayout(context),
          ),
        ),
      ),
    );
  }

  Widget _buildNormalLayout(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Logo and Welcome
        Column(
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: const DecorationImage(
                  image: AssetImage('assets/logo_stock.png'),
                  fit: BoxFit.cover,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'YB Stock Opname',
              style: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16.h),
            Text(
              'Aplikasi manajemen stok barang. Silakan login untuk mulai menggunakan aplikasi.',
              style: TextStyle(fontSize: 18.sp, color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        SizedBox(height: 32.h),
        // Login Card
        Container(
          width: 420.w > 360.w ? 420.w : 360.w,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 16.r,
                offset: Offset(0, 6.h),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: controller.usernameController,
                key: const Key('login_username'),
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  prefixIcon: const Icon(Icons.person),
                  isDense: true,
                ),
              ),
              SizedBox(height: 16.h),
              Obx(
                () => TextField(
                  controller: controller.passwordController,
                  key: const Key('login_password'),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    prefixIcon: const Icon(Icons.lock),
                    isDense: true,
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isPasswordVisible.value
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        controller.isPasswordVisible.toggle();
                      },
                    ),
                  ),
                  obscureText: !controller.isPasswordVisible.value,
                ),
              ),
              SizedBox(height: 22.h),
              Obx(
                () => ElevatedButton.icon(
                  icon: Icon(Icons.login, size: 20.w),
                  label: controller.isLoading.value
                      ? SizedBox(
                          height: 18.h,
                          width: 18.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text('Login', style: TextStyle(fontSize: 16.sp)),
                  onPressed: controller.isLoading.value
                      ? null
                      : () => controller.login(),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 7.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10.h),
              TextButton(
                onPressed: () {
                  Get.toNamed('/register');
                },
                child: Text(
                  'Belum punya akun? Daftar',
                  style: TextStyle(fontSize: 15.sp),
                ),
              ),
              SizedBox(height: 10.h),
              Obx(() {
                if (controller.hasStoredUser.value) {
                  return Column(
                    children: [
                      Divider(),
                      Text(
                        'Akun tersimpan ditemukan',
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      ElevatedButton(
                        onPressed: () => Get.offAllNamed('/stok-opname'),
                        child: Text(
                          'Lanjutkan sebagai tersimpan',
                          style: TextStyle(fontSize: 15.sp),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[600],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return SizedBox.shrink();
              }),
            ],
          ),
        ),
        SizedBox(height: 32.h),
        Text(
          '© 2025 Stock Opname App',
          style: TextStyle(fontSize: 12.sp, color: Colors.grey[500]),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
