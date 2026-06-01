import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PlatformUtils {

  // Call this in main.dart before runApp
  static void configureSystemUI() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Android: white icons
        statusBarBrightness: Brightness.dark,       // iOS: white icons
        systemNavigationBarColor: Color(0xFF050510),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  // iOS has a notch/dynamic island — add safe padding
  static double get topPadding {
    return Platform.isIOS ? 0 : 0; // handled by SafeArea
  }

  // iOS bottom home indicator needs extra padding
  static double bottomNavHeight(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    return 72.0 + bottomPadding;
  }

  // iOS font rendering is slightly different — adjust sizes
  static double scaledFontSize(double size) {
    return Platform.isIOS ? size : size;
  }

  // Haptic feedback (works on both platforms)
  static void lightHaptic() {
    HapticFeedback.lightImpact();
  }

  static void mediumHaptic() {
    HapticFeedback.mediumImpact();
  }

  static void heavyHaptic() {
    HapticFeedback.heavyImpact();
  }

  // Haptic on quest completion
  static void questCompleteHaptic() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 100), () {
      HapticFeedback.mediumImpact();
    });
  }

  // Haptic on level up
  static void levelUpHaptic() {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 120), () {
      HapticFeedback.heavyImpact();
    });
    Future.delayed(const Duration(milliseconds: 280), () {
      HapticFeedback.heavyImpact();
    });
  }
}
