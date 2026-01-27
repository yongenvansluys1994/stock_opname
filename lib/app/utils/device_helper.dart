import 'package:flutter/material.dart';

class DeviceHelper {
  /// Returns true if the device is considered a tablet (shortestSide >= 600)
  static bool isTablet(BuildContext context) {
    final shortestSide = MediaQuery.of(context).size.shortestSide;
    return shortestSide >= 600;
  }

  /// Returns true if the device is a tablet in landscape orientation
  static bool isTabletLandscape(BuildContext context) {
    final tablet = isTablet(context);
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return tablet && isLandscape;
  }
}
