import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
// Extension for Widget
import 'package:flutter/material.dart';

class TrialService extends GetxService {
  final storage = GetStorage();

  final RxBool isTrial = true.obs;
  final Rxn<DateTime> trialExpiresAt = Rxn<DateTime>();
  final RxBool isExpired = false.obs;
  final RxInt daysRemaining = 0.obs;

  Future<TrialService> init() async {
    loadTrialStatus();
    return this;
  }

  void loadTrialStatus() {
    print('\n=== TRIAL SERVICE LOAD ===');
    final user = storage.read('saved_user');
    if (user != null && user is Map) {
      final role = user['role'] ?? 'pegawai';
      print('User role: $role');
      print('is_trial from storage: ${user['is_trial']}');
      print('trial_expires_at from storage: ${user['trial_expires_at']}');
      final licenseToken = user['license_token'];
      final tokenPreview =
          (licenseToken != null && licenseToken.toString().isNotEmpty)
          ? licenseToken.toString().substring(
              0,
              licenseToken.toString().length > 20
                  ? 20
                  : licenseToken.toString().length,
            )
          : 'null';
      print('license_token from storage: $tokenPreview...');

      // Cek apakah user punya license_token (Pro)
      // License token bisa dari owner yang share ke pegawai via toko
      var hasLicenseToken =
          user['license_token'] != null && user['license_token'] != '';

      // Untuk pegawai, cek juga license_token dari toko jika user tidak punya
      final hasTokoLicense = false; // Default false
      if (!hasLicenseToken && role != 'owner') {
        // Cek license_token dari data toko
        final toko = user['toko'];
        if (toko != null && toko is Map) {
          final tokoLicenseToken = toko['license_token'];
          final hasTokoLicenseToken =
              tokoLicenseToken != null &&
              tokoLicenseToken.toString().isNotEmpty;
          if (hasTokoLicenseToken) {
            print('✅ User ${role} is PRO via TOKO license token');
            // Override user license_token dengan toko license_token untuk trial checking
            user['license_token'] = tokoLicenseToken;
            hasLicenseToken = true;
          }
        }
      }

      print('Has license token (user): $hasLicenseToken');
      print('Has license token (toko): $hasTokoLicense');

      // Jika ada license token (dari user atau toko) = Pro (tidak trial)
      if (hasLicenseToken) {
        print('✅ User is PRO (has license token from user or toko)');
        isTrial.value = false;
        isExpired.value = false;
        daysRemaining.value = 999;
        print(
          'Trial status: isTrial=false, isExpired=false, daysRemaining=999',
        );
        return;
      }

      // Owner tanpa license = trial (akan diminta aktivasi)
      // Pegawai tanpa license = ikut trial owner
      if (role == 'owner') {
        print('\n⚠️ Owner WITHOUT license token');
        // Owner cek trial sendiri
        final isTrialOwner = user['is_trial'] == 1 || user['is_trial'] == true;
        print(
          'is_trial value check: ${user['is_trial']} => isTrialOwner: $isTrialOwner',
        );
        isTrial.value = isTrialOwner;

        if (isTrialOwner) {
          print('Owner is in TRIAL mode');
          final expiresAtStr = user['trial_expires_at'];
          if (expiresAtStr != null && expiresAtStr is String) {
            try {
              final expiresAt = DateTime.parse(expiresAtStr);
              trialExpiresAt.value = expiresAt;

              final now = DateTime.now();
              final diff = expiresAt.difference(now);
              daysRemaining.value = diff.inDays;
              isExpired.value = diff.isNegative;
              print('Trial expires: $expiresAt');
              print(
                'Days remaining: ${daysRemaining.value}, isExpired: ${isExpired.value}',
              );
            } catch (e) {
              print('❌ Error parsing trial date: $e');
            }
          } else {
            print('❌ trial_expires_at is null or not string');
          }
        } else {
          print('✅ Owner is NOT in trial (is_trial = 0)');
          daysRemaining.value = 999;
        }
      } else {
        // Pegawai: cek trial dari user sendiri (ikut owner's trial)
        print('\n⚠️ Pegawai WITHOUT license token');
        final isTrialUser = user['is_trial'] == 1 || user['is_trial'] == true;
        isTrial.value = isTrialUser;

        if (isTrialUser) {
          print('Pegawai is in TRIAL mode');
          final expiresAtStr = user['trial_expires_at'];
          if (expiresAtStr != null && expiresAtStr is String) {
            try {
              final expiresAt = DateTime.parse(expiresAtStr);
              trialExpiresAt.value = expiresAt;

              final now = DateTime.now();
              final diff = expiresAt.difference(now);
              daysRemaining.value = diff.inDays;
              isExpired.value = diff.isNegative;
              print('Trial expires: $expiresAt');
              print(
                'Days remaining: ${daysRemaining.value}, isExpired: ${isExpired.value}',
              );
            } catch (e) {
              print('❌ Error parsing trial date: $e');
            }
          } else {
            print('❌ trial_expires_at is null or not string');
          }
        } else {
          print('✅ Pegawai is NOT in trial (is_trial = 0)');
          daysRemaining.value = 999;
        }
      }
    }
  }

  bool canUseFeature(String featureKey) {
    // Owner bisa semua
    if (!isTrial.value) return true;

    // Trial expired = lock semua
    if (isExpired.value) return false;

    // Trial aktif = bisa semua
    return true;
  }

  void showLockedFeature(String featureName) {
    if (isExpired.value) {
      Get.dialog(
        _TrialExpiredDialog(
          onActivate: () {
            Get.back();
            Get.toNamed('/license');
          },
        ),
      );
    }
  }

  String get statusMessage {
    if (!isTrial.value) return 'Lisensi Owner Aktif';
    if (isExpired.value) return 'Trial Berakhir - Aktivasi Sekarang';
    if (daysRemaining.value <= 3) {
      return 'Trial berakhir ${daysRemaining.value} hari lagi';
    }
    return 'Trial aktif (${daysRemaining.value} hari lagi)';
  }

  bool get shouldShowWarning =>
      isTrial.value && daysRemaining.value <= 3 && !isExpired.value;
}

class _TrialExpiredDialog extends StatelessWidget {
  final VoidCallback onActivate;

  const _TrialExpiredDialog({required this.onActivate});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.lock, color: Colors.red),
          SizedBox(width: 8),
          Text('Trial Berakhir'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_off, size: 64, color: Colors.orange),
          SizedBox(height: 16),
          Text(
            'Masa trial Anda telah berakhir.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Aktivasi lisensi untuk melanjutkan menggunakan aplikasi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: Text('Nanti')),
        ElevatedButton.icon(
          onPressed: onActivate,
          icon: Icon(Icons.vpn_key),
          label: Text('Aktivasi Lisensi'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
