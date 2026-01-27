import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/data/providers/license_api_client.dart';
import 'package:stock_opname/app/services/trial_service.dart';
import 'package:stock_opname/app/services/api_service.dart';
import 'package:stock_opname/widgets/snackbar.dart';
import 'dart:convert';

class LicenseController extends GetxController {
  final storage = GetStorage();
  final RxBool isLoading = false.obs;
  final RxString currentRole = ''.obs;
  final RxString userName = ''.obs;
  final RxString deviceId = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserInfo();
    _generateDeviceId();
  }

  void _loadUserInfo() {
    final user = storage.read('saved_user');
    if (user != null && user is Map) {
      currentRole.value = user['role'] ?? 'pegawai';
      userName.value = user['nama'] ?? user['username'] ?? 'User';
    }
  }

  void _generateDeviceId() {
    // Simple device ID generation (bisa diganti dengan device_info_plus nanti)
    final stored = storage.read('device_id');
    if (stored != null) {
      deviceId.value = stored;
    } else {
      deviceId.value = 'DEVICE-${DateTime.now().millisecondsSinceEpoch}';
      storage.write('device_id', deviceId.value);
    }
  }

  Future<void> activateToken(String licenseKey) async {
    if (licenseKey.trim().isEmpty) {
      SnackbarHelper.errorTop('Error', 'License key tidak boleh kosong');
      return;
    }

    isLoading.value = true;
    try {
      // Use kasirpro license API
      final apiClient = LicenseApiClient();

      // Get user ID from storage
      final user = storage.read('saved_user');
      String? accountId;
      if (user != null && user is Map && user['id'] != null) {
        accountId = user['id'].toString();
      }

      // Activate license with kasirpro server
      final jwt = await apiClient.activate(
        licenseKey: licenseKey.trim(),
        deviceId: deviceId.value,
        accountId: accountId,
      );

      // Decode JWT to get claims (without verification for now)
      final parts = jwt.split('.');
      if (parts.length != 3) {
        throw Exception('Invalid JWT format');
      }

      // Decode payload (base64url)
      String normalized = parts[1].replaceAll('-', '+').replaceAll('_', '/');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }
      final payloadJson = utf8.decode(base64.decode(normalized));
      final payload = jsonDecode(payloadJson);

      print('JWT Payload: $payload');

      // Update local user data
      final currentUser = storage.read('saved_user');
      if (currentUser != null && currentUser is Map) {
        currentUser['role'] = 'owner'; // Upgrade to owner
        currentUser['is_trial'] = 0; // No longer trial
        currentUser['trial_expires_at'] = null;
        currentUser['license_token'] = jwt; // Save JWT
        currentUser['license_key'] = licenseKey.trim();
        currentUser['plan'] = payload['plan'] ?? 'pro';
        currentUser['license_expires_at'] = payload['expiresAt'];

        await storage.write('saved_user', currentUser);
        currentRole.value = 'owner';

        print('Local storage updated with license data');
      }

      // Reload TrialService to update status immediately
      if (Get.isRegistered<TrialService>()) {
        Get.find<TrialService>().loadTrialStatus();
      }

      // Reload controller state
      onInit();

      SnackbarHelper.successTop(
        'Berhasil',
        'Lisensi berhasil diaktivasi! Akun Anda sekarang Pro.',
      );

      // Reload app to apply new role
      Get.offAllNamed('/stok-opname');
    } catch (e) {
      String errorMsg = e.toString();
      print('❌ License activation error: $errorMsg');

      // Parse error messages from Laravel API
      // Laravel API returns: HTTP 404: {"success":false,"message":"License key not found","error":"not_found"}
      if (errorMsg.contains('not_found') || errorMsg.contains('not found')) {
        errorMsg = 'License key tidak ditemukan';
      } else if (errorMsg.contains('license_bound') ||
          errorMsg.contains('already bound')) {
        errorMsg = 'License sudah terikat dengan device lain';
      } else if (errorMsg.contains('inactive') ||
          errorMsg.contains('not active')) {
        errorMsg = 'License sudah tidak aktif';
      } else if (errorMsg.contains('expired') ||
          errorMsg.contains('has expired')) {
        errorMsg = 'License sudah expired';
      } else if (errorMsg.contains('max_devices') ||
          errorMsg.contains('device limit')) {
        errorMsg = 'Batas maksimal device sudah tercapai';
      } else if (errorMsg.contains('SocketException')) {
        errorMsg = 'Tidak dapat terhubung ke server license';
      } else if (errorMsg.contains('TimeoutException')) {
        errorMsg = 'Koneksi timeout. Coba lagi';
      } else if (errorMsg.contains('HTTP 4') || errorMsg.contains('HTTP 5')) {
        // Extract message from JSON if possible
        try {
          final match = RegExp(r'\{.*\}').firstMatch(errorMsg);
          if (match != null) {
            final json = jsonDecode(match.group(0)!);
            if (json['message'] != null) {
              errorMsg = json['message'];
            }
          }
        } catch (_) {
          errorMsg = 'Gagal aktivasi license. Periksa koneksi Anda';
        }
      }

      SnackbarHelper.errorTop('Gagal Aktivasi', errorMsg);
    } finally {
      isLoading.value = false;
    }
  }

  bool get isPro {
    final user = storage.read('saved_user');
    if (user != null && user is Map) {
      final role = user['role']?.toString().toLowerCase() ?? '';
      final licenseToken = user['license_token'];

      // Pro = Owner dengan license token yang valid
      return role == 'owner' &&
          licenseToken != null &&
          licenseToken.toString().trim().isNotEmpty;
    }
    return false;
  }

  bool get canActivate {
    final user = storage.read('saved_user');
    if (user == null || user is! Map) return false;

    final role = user['role']?.toString().toLowerCase() ?? '';
    final licenseToken = user['license_token'];

    // Bisa aktivasi jika:
    // 1. Role bukan pegawai/staff (admin/owner bisa aktivasi)
    // 2. Belum punya license token yang valid
    final isNotStaff = role != 'pegawai' && role != 'staff' && role != 'user';
    final hasNoValidLicense =
        licenseToken == null || licenseToken.toString().trim().isEmpty;

    return isNotStaff && hasNoValidLicense;
  }

  Future<void> resetLicense() async {
    isLoading.value = true;
    try {
      // Get current user data
      final currentUser = storage.read('saved_user');
      if (currentUser != null && currentUser is Map) {
        // Reset license data
        currentUser['role'] = 'admin'; // Downgrade ke admin
        currentUser['is_trial'] = 1; // Set ke trial
        currentUser['trial_expires_at'] = DateTime.now()
            .subtract(Duration(days: 1))
            .toIso8601String(); // Trial sudah expired
        currentUser['license_token'] = null; // Remove token
        currentUser['license_key'] = null; // Remove key
        currentUser['plan'] = 'unknown'; // Reset plan
        currentUser['license_expires_at'] = null; // Remove expiry

        await storage.write('saved_user', currentUser);
        currentRole.value = 'admin';

        print('License data reset successfully');
      }

      // Reload TrialService to update status immediately
      if (Get.isRegistered<TrialService>()) {
        Get.find<TrialService>().loadTrialStatus();
      }

      // Reload controller state
      onInit();

      SnackbarHelper.successTop(
        'Berhasil',
        'Lisensi berhasil direset. Akun Anda sekarang trial expired.',
      );

      // Reload app to apply changes
      Get.offAllNamed('/stok-opname');
    } catch (e) {
      print('❌ License reset error: $e');
      SnackbarHelper.errorTop(
        'Gagal',
        'Gagal mereset lisensi: ${e.toString()}',
      );
    } finally {
      isLoading.value = false;
    }
  }
}
