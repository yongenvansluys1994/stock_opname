import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/widgets/snackbar.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/app/services/trial_service.dart';
import 'dart:convert';

// Key used in storage for saved account (JSON/string)
const String _kStoredUserKey = 'saved_user';

class LoginController extends GetxController {
  final RxBool isPasswordVisible = false.obs;
  final GetStorage _store = GetStorage();

  // Text controllers for the UI
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // Exposed state whether a stored user was detected
  final hasStoredUser = false.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _checkStoredUser();
  }

  void _checkStoredUser() {
    try {
      final stored = _store.read(_kStoredUserKey);
      if (stored != null) {
        hasStoredUser.value = true;
        // Direct ke home jika user sudah tersimpan
        Future.microtask(() => Get.offAllNamed('/stok-opname'));
      } else {
        hasStoredUser.value = false;
      }
    } catch (e) {
      hasStoredUser.value = false;
      print('Error reading stored user: $e');
    }
  }

  /// Simpan akun/credential sederhana (bisa berupa map/json string)
  Future<void> saveUser(dynamic user) async {
    try {
      await _store.write(_kStoredUserKey, user);
      hasStoredUser.value = true;
    } catch (e) {
      print('Error saving user: $e');
    }
  }

  /// Hapus user tersimpan (logout)
  void clearStoredUser() {
    try {
      _store.remove(_kStoredUserKey);
      hasStoredUser.value = false;
    } catch (e) {
      print('Error clearing stored user: $e');
    }
  }

  /// Perform login against new login.php endpoint
  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      SnackbarHelper.errorTop('Error', 'Username dan password harus diisi');
      return;
    }

    isLoading.value = true;
    try {
      print('=== LOGIN FLOW START ===');
      print('Username: $username');

      // Call new login.php endpoint
      final result = await ApiService.login(
        username: username,
        password: password,
      );

      print('Login result: $result');

      if (result['success'] == true && result['data'] != null) {
        final userData = result['data']['user'];
        final tokoData = result['data']['toko'];

        print('User data dari database: $userData');
        print('Role: ${userData['role']}');
        print('License token: ${userData['license_token']}');
        print('Toko data: $tokoData');

        // Gabungkan user data dengan toko data
        if (tokoData != null && tokoData is Map) {
          userData['toko'] = tokoData;
          print('✅ Toko data merged into user data');
        } else {
          print('⚠️ No toko data in login response, fetching separately...');
          // Jika tidak ada toko data di response login, ambil dari endpoint toko
          final tokoId = userData['toko_id'];
          if (tokoId != null) {
            try {
              final tokoResult = await ApiService.getToko(tokoId);
              if (tokoResult['success'] == true && tokoResult['data'] != null) {
                userData['toko'] = tokoResult['data'];
                print('✅ Toko data fetched separately and merged');
              } else {
                print('❌ Failed to fetch toko data: ${tokoResult['message']}');
              }
            } catch (e) {
              print('❌ Error fetching toko data: $e');
            }
          }
        }

        // Save complete user data from database to GetStorage
        await saveUser(userData);

        // Refresh TrialService to load new user's trial status
        if (Get.isRegistered<TrialService>()) {
          final trialService = Get.find<TrialService>();
          trialService.loadTrialStatus();
          print('✅ TrialService refreshed after login');
        }

        // Navigate to home
        Get.offAllNamed('/stok-opname');
        SnackbarHelper.successTop(
          'Success',
          'Login berhasil sebagai ${userData['role']}',
        );
      } else {
        // Parse error message from backend
        String errorMsg = result['message'] ?? 'Login gagal';

        // Friendly error messages
        if (errorMsg.contains('password salah') ||
            errorMsg.contains('Username atau password salah')) {
          errorMsg = 'Username atau password salah';
        } else if (errorMsg.contains('tidak aktif') ||
            errorMsg.contains('not active')) {
          errorMsg = 'Akun Anda tidak aktif. Hubungi admin.';
        } else if (errorMsg.contains('not found') ||
            errorMsg.contains('tidak ditemukan')) {
          errorMsg = 'Username tidak ditemukan';
        }

        print('❌ Login failed: $errorMsg');
        SnackbarHelper.errorTop('Login Gagal', errorMsg);
      }
    } catch (e) {
      print('❌ Login exception: $e');
      String errorMsg = 'Tidak dapat terhubung ke server';

      // Parse connection errors
      if (e.toString().contains('SocketException')) {
        errorMsg = 'Tidak ada koneksi internet';
      } else if (e.toString().contains('TimeoutException')) {
        errorMsg = 'Koneksi timeout. Coba lagi.';
      } else if (e.toString().contains('FormatException')) {
        errorMsg = 'Error parsing data. Hubungi admin.';
      }

      SnackbarHelper.errorTop('Error', errorMsg);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
