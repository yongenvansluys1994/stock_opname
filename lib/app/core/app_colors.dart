import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Kelas untuk mendefinisikan semua warna yang digunakan dalam aplikasi
class AppColors {
  // Warna utama aplikasi
  static const Color primary = Color(0xFF6495ED); // Blue
  static const Color secondary = Color(0xFF9C27B0); // Purple
  
  // Theme-aware colors
  static Color get background => Get.isDarkMode ? Color(0xFF121212) : Color(0xFFF5F5F5);
  static Color get surface => Get.isDarkMode ? Color(0xFF1E1E1E) : Color(0xFFFFFFFF);

  // Gradient utama aplikasi
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6495ED), Color(0xFF9370DB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Warna teks (theme-aware)
  static Color get textPrimary => Get.isDarkMode ? Color(0xFFE0E0E0) : Color(0xFF212121);
  static Color get textSecondary => Get.isDarkMode ? Color(0xFFB0B0B0) : Color(0xFF757575);
  static const Color textWhite = Color(0xFFFFFFFF); // White
  static const Color textDark = Color(0xFF212121); // Dark Grey
  static Color get textHint => Get.isDarkMode ? Color(0xFF707070) : Color(0xFF9E9E9E);

  // Warna icon
  static const Color iconPrimary = Color(0xFF6495ED); // Blue
  static const Color iconSecondary = Color(0xFF757575); // Grey
  static const Color iconWhite = Color(0xFFFFFFFF); // White
  static const Color iconSuccess = Color(0xFF4CAF50); // Green
  static const Color iconWarning = Color(0xFFFF9800); // Orange
  static const Color iconError = Color(0xFFF44336); // Red

  // Warna untuk divider dan border (theme-aware)
  static Color get divider => Get.isDarkMode ? Color(0xFF424242) : Color(0xFFE0E0E0);
  static Color get border => Get.isDarkMode ? Color(0xFF616161) : Color(0xFFBDBDBD);

  // Warna untuk status
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color warning = Color(0xFFFF9800); // Orange
  static const Color error = Color(0xFFF44336); // Red
  static const Color info = Color(0xFF2196F3); // Blue

  // Shadow colors
  static const Color shadowLight = Color(0x1A000000); // Light shadow
  static const Color shadowMedium = Color(0x33000000); // Medium shadow
  static const Color shadowDark = Color(0x4D000000); // Dark shadow
}
