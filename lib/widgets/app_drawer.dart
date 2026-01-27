import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/routes/app_pages.dart';
import 'package:stock_opname/app/services/trial_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Use GetBuilder or reactive approach to rebuild when storage changes
    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary.withOpacity(0.1), Colors.white],
          ),
        ),
        child: _DrawerContent(),
      ),
    );
  }
}

// Separate widget to rebuild drawer content
class _DrawerContent extends StatelessWidget {
  const _DrawerContent();

  @override
  Widget build(BuildContext context) {
    // Read fresh data every time drawer is built
    final storage = GetStorage();
    final user = storage.read('saved_user');
    final userName = user != null && user is Map
        ? (user['nama'] ?? user['username'] ?? 'User')
        : 'User';
    final userRole = user != null && user is Map
        ? (user['role'] ?? 'pegawai')
        : 'pegawai';

    // Debug: Print user data
    print('=== DEBUG DRAWER BUILD ===');
    print('User data: $user');
    print('User role: $userRole');
    print('Role type: ${userRole.runtimeType}');
    print('Is owner/admin: ${userRole == 'owner' || userRole == 'admin'}');
    print('=========================');

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header with user info
        _buildHeader(userName, userRole),

        // Divider
        Divider(height: 1, thickness: 1),

        // Menu items
        _buildMenuItem(
          icon: Icons.dashboard,
          title: 'Dashboard',
          onTap: () {
            Get.back(); // Close drawer
            // Already on dashboard
          },
        ),
        // Only show for owner/admin
        if (userRole == 'owner' || userRole == 'admin')
          _buildMenuItem(
            icon: Icons.list_alt_outlined,
            title: 'Daftar Bahan',
            onTap: () {
              Get.back(); // Close drawer
              Get.toNamed(Routes.DAFTAR_BAHAN);
            },
          ),
        // Only show for owner/admin
        if (userRole == 'owner' || userRole == 'admin')
          _buildMenuItem(
            icon: Icons.store,
            title: 'Kelola Cabang',
            onTap: () {
              Get.back(); // Close drawer
              Get.toNamed(Routes.CABANG_TOKO);
            },
          ),

        // Only show for owner/admin
        if (userRole == 'owner' || userRole == 'admin')
          _buildMenuItem(
            icon: Icons.people,
            title: 'Kelola User',
            onTap: () {
              Get.back(); // Close drawer
              Get.toNamed(Routes.USER_MANAGEMENT);
            },
          ),

        // Cabang Toko - Only for owner
        if (userRole == 'owner')
          _buildMenuItem(
            icon: Icons.store_mall_directory,
            title: 'Cabang Toko',
            onTap: () {
              Get.back(); // Close drawer
              Get.toNamed(Routes.CABANG_TOKO);
            },
          ),

        _buildMenuItem(
          icon: Icons.history,
          title: 'Riwayat Opname',
          onTap: () {
            Get.back();
            Get.toNamed(Routes.LAPORAN_HISTORY);
          },
        ),

        _buildMenuItem(
          icon: Icons.assessment,
          title: 'Laporan Stok',
          onTap: () {
            Get.back();
            Get.toNamed(Routes.LAPORAN);
          },
        ),

        Divider(height: 1, thickness: 1),

        // License menu
        _buildMenuItem(
          icon: Icons.workspace_premium,
          title: 'Lisensi',
          onTap: () {
            Get.back();
            Get.toNamed(Routes.LICENSE);
          },
        ),

        // Settings section (future)
        _buildMenuItem(
          icon: Icons.settings,
          title: 'Pengaturan',
          onTap: () {
            Get.back();
            Get.toNamed(Routes.SETTINGS);
          },
        ),

        Divider(height: 1, thickness: 1),

        // Logout
        _buildMenuItem(
          icon: Icons.logout,
          title: 'Logout',
          textColor: Colors.red,
          iconColor: Colors.red,
          onTap: () => _showLogoutDialog(context),
        ),

        // Version info
        Padding(
          padding: EdgeInsets.all(16.w),
          child: Center(
            child: Text(
              'Version 1.0.0',
              style: TextStyle(fontSize: 11.sp, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _buildHeader(String userName, String userRole) {
    return UserAccountsDrawerHeader(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
      ),
      currentAccountPicture: CircleAvatar(
        backgroundColor: Colors.white,
        child: Text(
          userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : 'U',
          style: TextStyle(
            fontSize: 32.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
      accountName: Text(
        userName,
        style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
      ),
      accountEmail: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          _getRoleLabel(userRole),
          style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  static String _getRoleLabel(String role) {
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

  static Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? AppColors.iconPrimary,
        size: 24.sp,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
          color: textColor ?? AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
      dense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
    );
  }

  static void _showLogoutDialog(BuildContext context) {
    Get.back(); // Close drawer first

    Get.dialog(
      AlertDialog(
        title: Row(
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8.w),
            Text('Konfirmasi Logout'),
          ],
        ),
        content: Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              // Clear user data dari GetStorage
              final storage = GetStorage();
              storage.remove('saved_user');

              // Reset TrialService to default state
              if (Get.isRegistered<TrialService>()) {
                final trialService = Get.find<TrialService>();
                trialService.isTrial.value = true;
                trialService.isExpired.value = false;
                trialService.daysRemaining.value = 0;
                trialService.trialExpiresAt.value = null;
                print('✅ TrialService reset on logout');
              }

              // Close dialog dan navigate ke login
              Get.back();
              Get.offAllNamed(Routes.LOGIN);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Logout'),
          ),
        ],
      ),
    );
  }
}
