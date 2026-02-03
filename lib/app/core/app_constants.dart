import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Kelas untuk mendefinisikan semua konstanta aplikasi
class AppConstants {
  // Informasi Aplikasi
  static const String appName = 'Stock Opname';
  static const String appVersion = '1.0.13';

  // UI Constants - akan diupdate dengan ScreenUtil
  static const double borderRadius = 8.0;
  static const double borderRadiusLarge = 12.0;
  static const double borderRadiusSmall = 4.0;

  // Padding & Margins - akan diupdate dengan ScreenUtil
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
}

/// Kelas untuk responsive dimensions menggunakan ScreenUtil
class ResponsiveDimensions {
  // UI Constants dengan ScreenUtil
  static double get borderRadius => 8.0.r;
  static double get borderRadiusLarge => 12.0.r;
  static double get borderRadiusSmall => 4.0.r;

  // Padding & Margins dengan ScreenUtil
  static double get paddingSmall => 8.w;
  static double get paddingMedium => 16.0.w;
  static double get paddingLarge => 24.0.w;
  static double get paddingXLarge => 32.0.w;

  // Icon Sizes dengan ScreenUtil
  static double get iconSizeSmall => 16.0.w;
  static double get iconSizeMedium => 24.0.w;
  static double get iconSizeLarge => 32.0.w;
  static double get iconSizeXLarge => 48.0.w;

  // Font Sizes dengan ScreenUtil
  static double get fontSizeSmall => 12.0.sp;
  static double get fontSizeMedium => 14.0.sp;
  static double get fontSizeLarge => 16.0.sp;
  static double get fontSizeXLarge => 18.0.sp;
  static double get fontSizeTitle => 20.0.sp;
  static double get fontSizeHeading => 24.0.sp;

  // Heights dengan ScreenUtil
  static double get appBarHeight => 60.0.h;
  static double get drawerWidth => 280.0.w;

  // Elevations
  static double get elevationLow => 2.0;
  static double get elevationMedium => 4.0;
  static double get elevationHigh => 8.0;
}
