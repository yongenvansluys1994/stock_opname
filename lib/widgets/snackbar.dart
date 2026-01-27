import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:stock_opname/app/core/index.dart';
import 'package:stock_opname/app/utils/device_helper.dart';

enum SnackbarType { success, error, info }

class SnackbarHelper {
  /// Show snackbar at TOP
  static void showTop(
    String title,
    String message,
    SnackbarType type, {
    Duration duration = const Duration(seconds: 2),
  }) {
    Color backgroundColor;
    Color textColor;
    late IconData icon;
    late Color iconColor;

    switch (type) {
      case SnackbarType.success:
        backgroundColor = Colors.white;
        textColor = Colors.black;
        icon = Icons.check_circle;
        iconColor = Colors.green;
        break;
      case SnackbarType.error:
        backgroundColor = Colors.red;
        textColor = Colors.white;
        icon = Icons.cancel;
        iconColor = Colors.white;
        break;
      case SnackbarType.info:
        backgroundColor = Colors.white;
        textColor = Colors.black;
        icon = Icons.priority_high;
        iconColor = AppColors.primary;
        break;
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: textColor,
      icon: Icon(
        icon,
        color: iconColor,
        size: 30,
      ),
      margin: EdgeInsets.all(16),
      borderRadius: 8,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
      animationDuration: const Duration(milliseconds: 500),
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 6.h,
      ),
      titleText: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: DeviceHelper.isTabletLandscape(Get.context!)
              ? 7.sp
              : 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      messageText: Text(
        message,
        style: TextStyle(
          color: textColor,
          fontSize: DeviceHelper.isTabletLandscape(Get.context!)
              ? 6.sp
              : 12.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  /// Show snackbar at BOTTOM
  static void showBottom(
    String title,
    String message,
    SnackbarType type, {
    Duration duration = const Duration(seconds: 2),
  }) {
    Color backgroundColor;
    Color textColor;
    late IconData icon;
    late Color iconColor;

    switch (type) {
      case SnackbarType.success:
        backgroundColor = Colors.white;
        textColor = Colors.black;
        icon = Icons.check_circle;
        iconColor = Colors.green;
        break;
      case SnackbarType.error:
        backgroundColor = Colors.red;
        textColor = Colors.white;
        icon = Icons.cancel;
        iconColor = Colors.white;
        break;
      case SnackbarType.info:
        backgroundColor = Colors.white;
        textColor = Colors.black;
        icon = Icons.priority_high;
        iconColor = AppColors.primary;
        break;
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor,
      colorText: textColor,
      icon: Icon(
        icon,
        color: iconColor,
        size: 30,
      ),
      margin: EdgeInsets.all(16),
      borderRadius: 8,
      duration: duration,
      isDismissible: true,
      forwardAnimationCurve: Curves.easeOutBack,
      reverseAnimationCurve: Curves.easeInBack,
      animationDuration: const Duration(milliseconds: 500),
      padding: EdgeInsets.symmetric(
        horizontal: 20.w,
        vertical: 6.h,
      ),
      titleText: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: DeviceHelper.isTabletLandscape(Get.context!)
              ? 7.sp
              : 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      messageText: Text(
        message,
        style: TextStyle(
          color: textColor,
          fontSize: DeviceHelper.isTabletLandscape(Get.context!)
              ? 6.sp
              : 14.sp,
          fontWeight: FontWeight.w400,
        ),
      ),
      boxShadows: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          spreadRadius: 1,
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  // Shorthand methods
  static void successTop(String title, String message) =>
      showTop(title, message, SnackbarType.success);

  static void errorTop(String title, String message) =>
      showTop(title, message, SnackbarType.error);

  static void infoTop(String title, String message) =>
      showTop(title, message, SnackbarType.info);

  static void successBottom(String title, String message) =>
      showBottom(title, message, SnackbarType.success);

  static void errorBottom(String title, String message) =>
      showBottom(title, message, SnackbarType.error);

  static void infoBottom(String title, String message) =>
      showBottom(title, message, SnackbarType.info);
}
