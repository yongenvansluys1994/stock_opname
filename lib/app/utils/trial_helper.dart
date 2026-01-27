import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:stock_opname/app/services/trial_service.dart';

/// Helper untuk setup trial data (temporary - untuk testing)
/// Nanti akan diganti dengan data dari login API
class TrialHelper {
  static void setupTrialDataForTesting() {
    final storage = GetStorage();
    final user = storage.read('saved_user');
    
    if (user != null && user is Map) {
      // Tambahkan trial info jika belum ada
      if (!user.containsKey('is_trial')) {
        user['is_trial'] = 1; // 1 = trial aktif
        
        // Set trial 2 hari dari sekarang (default untuk user baru)
        final expiresAt = DateTime.now().add(Duration(days: 2));
        user['trial_expires_at'] = expiresAt.toIso8601String();
        
        // Save back
        storage.write('saved_user', user);
        
        print('✅ Trial 2 HARI aktif untuk user: ${user['username']}');
        print('   Expires at: ${user['trial_expires_at']}');
        
        // Reload trial service
        if (Get.isRegistered<TrialService>()) {
          Get.find<TrialService>().loadTrialStatus();
        }
      }
    }
  }
  
  /// Set trial expired untuk testing
  static void setTrialExpiredForTesting() {
    final storage = GetStorage();
    final user = storage.read('saved_user');
    
    if (user != null && user is Map) {
      user['is_trial'] = 1;
      // Set expired kemarin
      final expiresAt = DateTime.now().subtract(Duration(days: 1));
      user['trial_expires_at'] = expiresAt.toIso8601String();
      
      storage.write('saved_user', user);
      
      print('❌ Trial set to EXPIRED');
      
      // Reload trial service
      if (Get.isRegistered<TrialService>()) {
        Get.find<TrialService>().loadTrialStatus();
      }
    }
  }
  
  /// Set trial 2 hari lagi (untuk testing warning)
  static void setTrialWarningForTesting() {
    final storage = GetStorage();
    final user = storage.read('saved_user');
    
    if (user != null && user is Map) {
      user['is_trial'] = 1;
      // 2 hari lagi
      final expiresAt = DateTime.now().add(Duration(days: 2));
      user['trial_expires_at'] = expiresAt.toIso8601String();
      
      storage.write('saved_user', user);
      
      print('⚠️ Trial set to 2 days remaining');
      
      // Reload trial service
      if (Get.isRegistered<TrialService>()) {
        Get.find<TrialService>().loadTrialStatus();
      }
    }
  }
  
  /// Upgrade ke owner (simulate token activation)
  static void upgradeToOwner() {
    final storage = GetStorage();
    final user = storage.read('saved_user');
    
    if (user != null && user is Map) {
      user['role'] = 'owner';
      user['is_trial'] = 0;
      user['trial_expires_at'] = null;
      user['license_token'] = 'LICENSE-STOCKOPNAME-TEST12345678';
      
      storage.write('saved_user', user);
      
      print('👑 Upgraded to OWNER');
      
      // Reload trial service
      if (Get.isRegistered<TrialService>()) {
        Get.find<TrialService>().loadTrialStatus();
      }
    }
  }
}
