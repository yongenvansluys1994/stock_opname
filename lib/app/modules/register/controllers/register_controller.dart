import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/widgets/dismiss_keyboard.dart';

import 'package:stock_opname/widgets/snackbar.dart';

class RegisterController extends GetxController {
  final RxBool isPasswordVisible = false.obs;
  final TextEditingController namaController = TextEditingController();
  final TextEditingController namaTokoController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController alamatTokoController = TextEditingController();
  final TextEditingController teleponTokoController = TextEditingController();

  final isLoading = false.obs;

  @override
  void onClose() {
    namaController.dispose();
    namaTokoController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    alamatTokoController.dispose();
    teleponTokoController.dispose();
    super.onClose();
  }

  Future<void> register() async {
    final nama = namaController.text.trim();
    final namaToko = namaTokoController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text;
    final alamatToko = alamatTokoController.text.trim();
    final teleponToko = teleponTokoController.text.trim();

    if (nama.isEmpty ||
        username.isEmpty ||
        password.isEmpty ||
        namaToko.isEmpty) {
      SnackbarHelper.errorTop(
        'Error',
        'Nama, username, password, dan nama toko harus diisi',
      );
      return;
    }

    if (password.length < 6) {
      SnackbarHelper.errorTop('Error', 'Password minimal 6 karakter');
      return;
    }

    isLoading.value = true;
    try {
      print('=== REGISTER START ===');
      print('Username: $username');
      print('Nama Toko: $namaToko');

      // Use Laravel API via ApiService
      final result = await ApiService.register(
        username: username,
        password: password,
        nama: nama,
        namaToko: namaToko,
        alamatToko: alamatToko.isEmpty ? null : alamatToko,
        teleponToko: teleponToko.isEmpty ? null : teleponToko,
      );

      print('Register result: $result');

      if (result['success'] == true) {
        final msg = result['message'] ?? 'Registrasi berhasil!';
        final userData = result['data']?['user'];

        print('✅ Registration successful!');
        print('User data: $userData');

        // Lanjut ke Login agar user masuk
        Future.microtask(() async {
          dismissKeyboard();
          Get.back();
          await Future.delayed(const Duration(milliseconds: 200));
          SnackbarHelper.successTop('Success', msg);
        });
      } else {
        final msg = result['message'] ?? 'Registrasi gagal';
        print('❌ Registration failed: $msg');

        // Parse friendly error messages
        String errorMsg = msg;
        if (msg.toString().toLowerCase().contains('username already exists') ||
            msg.toString().toLowerCase().contains('sudah digunakan')) {
          errorMsg = 'Username sudah digunakan';
        } else if (msg.toString().toLowerCase().contains('validation')) {
          errorMsg = 'Data tidak valid, periksa kembali form Anda';
        } else if (msg.toString().toLowerCase().contains('socket')) {
          errorMsg = 'Tidak dapat terhubung ke server';
        } else if (msg.toString().toLowerCase().contains('timeout')) {
          errorMsg = 'Koneksi timeout. Coba lagi';
        }

        SnackbarHelper.errorTop('Register Gagal', errorMsg);
      }
    } catch (e, stackTrace) {
      print('❌ Register error: $e');
      print('StackTrace: $stackTrace');
      SnackbarHelper.errorTop('Register', 'Tidak dapat terhubung ke server');
    } finally {
      isLoading.value = false;
      print('=== REGISTER END ===');
    }
  }
}
