import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/modules/stok_opname/models/user_model.dart';
import '../controllers/user_management_controller.dart';

class UserManagementView extends GetView<UserManagementController> {
  const UserManagementView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: GradientAppBar(title: 'Kelola User', toolbarHeight: 50),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddUserDialog(context),
        backgroundColor: AppColors.primary,
        icon: Icon(Icons.person_add, color: Colors.white),
        label: Text('Tambah User', style: TextStyle(color: Colors.white)),
      ),
      body: Column(
        children: [
          _buildSummaryCards(),
          _buildSearchBar(),
          Expanded(child: _buildUserList()),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Obx(
      () => Container(
        margin: EdgeInsets.all(16.w),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _summaryItem(
                'Total',
                '${controller.totalUsers}',
                Icons.people,
                AppColors.primary,
              ),
            ),
            Container(height: 30.h, width: 1, color: Colors.grey.shade300),
            Expanded(
              child: _summaryItem(
                'Owner',
                '${controller.ownerCount}',
                Icons.workspace_premium,
                Colors.purple,
              ),
            ),
            Container(height: 30.h, width: 1, color: Colors.grey.shade300),
            Expanded(
              child: _summaryItem(
                'Admin',
                '${controller.adminCount}',
                Icons.star,
                Colors.orange,
              ),
            ),
            Container(height: 30.h, width: 1, color: Colors.grey.shade300),
            Expanded(
              child: _summaryItem(
                'Pegawai',
                '${controller.pegawaiCount}',
                Icons.person,
                Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20.sp),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10.sp, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: TextField(
        onChanged: (value) => controller.searchQuery.value = value,
        decoration: InputDecoration(
          hintText: 'Cari user...',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r)),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 12.h,
          ),
        ),
      ),
    );
  }

  Widget _buildUserList() {
    return Obx(() {
      if (controller.loading.value) {
        return Center(child: CircularProgressIndicator());
      }

      final users = controller.filteredUsers;
      if (users.isEmpty) {
        return Center(
          child: Text('Belum ada user', style: TextStyle(color: Colors.grey)),
        );
      }

      return ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: users.length,
        itemBuilder: (context, index) => _buildUserCard(users[index]),
      );
    });
  }

  Widget _buildUserCard(User user) {
    final isOwner = user.role == 'owner';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: user.isActive ? Colors.green.shade200 : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: user.isActive ? AppColors.primary : Colors.grey,
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: TextStyle(color: Colors.white),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '@${user.username}',
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    _roleBadge(user.role),
                    SizedBox(width: 8.w),
                    if (!user.isActive) _statusBadge('Nonaktif', Colors.red),
                  ],
                ),
              ],
            ),
          ),
          if (!isOwner)
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert),
              onSelected: (value) => _handleUserAction(value, user),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Row(
                    children: [
                      Icon(user.isActive ? Icons.block : Icons.check, size: 18),
                      SizedBox(width: 8),
                      Text(user.isActive ? 'Nonaktifkan' : 'Aktifkan'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Hapus', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _roleBadge(String role) {
    Color color;
    String label;

    switch (role) {
      case 'owner':
        color = Colors.purple;
        label = '👑 Owner';
        break;
      case 'admin':
        color = Colors.orange;
        label = '⭐ Admin';
        break;
      case 'pegawai':
      default:
        color = Colors.blue;
        label = '👤 Pegawai';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.sp,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 9.sp, color: color),
      ),
    );
  }

  void _handleUserAction(String action, User user) {
    switch (action) {
      case 'toggle':
        controller.toggleUserActive(user);
        break;
      case 'edit':
        _showEditUserDialog(user);
        break;
      case 'delete':
        _showDeleteConfirmation(user);
        break;
    }
  }

  void _showAddUserDialog(BuildContext context) {
    final nameController = TextEditingController();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final roleValue = 'pegawai'.obs;

    Get.dialog(
      AlertDialog(
        title: Text('Tambah User Baru'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: usernameController,
                decoration: InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12.h),
              Obx(
                () => DropdownButtonFormField<String>(
                  value: roleValue.value,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'admin', child: Text('⭐ Admin')),
                    DropdownMenuItem(
                      value: 'pegawai',
                      child: Text('👤 Pegawai'),
                    ),
                  ],
                  onChanged: (val) => roleValue.value = val!,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          Obx(
            () => ElevatedButton(
              onPressed: controller.isCreating.value
                  ? null
                  : () {
                      final name = nameController.text.trim();
                      final username = usernameController.text.trim();
                      final password = passwordController.text;

                      if (name.isEmpty ||
                          username.isEmpty ||
                          password.isEmpty) {
                        Get.snackbar('Error', 'Semua field harus diisi');
                        return;
                      }

                      controller.createUser(
                        username: username,
                        password: password,
                        name: name,
                        role: roleValue.value,
                      );
                    },
              child: controller.isCreating.value
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Simpan'),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog(User user) {
    final nameController = TextEditingController(text: user.name);
    final roleValue = user.role.obs;

    Get.dialog(
      AlertDialog(
        title: Text('Edit User'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Nama',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12.h),
            if (user.role != 'owner')
              Obx(
                () => DropdownButtonFormField<String>(
                  value: roleValue.value,
                  decoration: InputDecoration(
                    labelText: 'Role',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem(value: 'admin', child: Text('⭐ Admin')),
                    DropdownMenuItem(
                      value: 'pegawai',
                      child: Text('👤 Pegawai'),
                    ),
                  ],
                  onChanged: (val) => roleValue.value = val!,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              controller.updateUser(
                id: user.id,
                name: nameController.text.trim(),
                role: roleValue.value,
              );
              Get.back();
            },
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(User user) {
    Get.dialog(
      AlertDialog(
        title: Text('Hapus User'),
        content: Text('Yakin hapus user "${user.name}"?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Batal')),
          ElevatedButton(
            onPressed: () {
              controller.deleteUser(user);
              Get.back();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
