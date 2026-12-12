import 'package:flutter/material.dart';

class WrappedMotionTokens {
  static const headingCharMs = 28;
  static const cursorBlink = Duration(milliseconds: 1100);
  static const blockFade = Duration(milliseconds: 420);
  static const blockStagger = Duration(milliseconds: 60);
  static const blockOffsetY = 14.0;
  static const countUp = Duration(milliseconds: 1100);
  static const barGrow = Duration(milliseconds: 900);
  static const overshootCurve = Cubic(0.34, 1.45, 0.64, 1.0);
  static const easeOutCubic = Curves.easeOutCubic;
  static const wipe = Duration(milliseconds: 280);
  static const wipeRgbSplitPx = 3.0;
  static const introFloat = Duration(milliseconds: 6000);
  static const introTiltDeg = 6.0;
  static const carouselCenterScale = 1.0;
  static const carouselNeighborScale = 0.94;
  static const carouselNeighborOpacity = 0.85;
  static const carouselParallaxPx = 8.0;
  static const minTapTarget = 48.0;
}

class WrappedTrophyTierColors {
  static const platinum = Color(0xFF79C8FF);
  static const gold = Color(0xFFF5C542);
  static const silver = Color(0xFFCDD7E3);
  static const bronze = Color(0xFFD48A5B);

  static Color forTier(String tier) {
    switch (tier) {
      case 'platinum':
        return platinum;
      case 'gold':
        return gold;
      case 'silver':
        return silver;
      default:
        return bronze;
    }
  }
}
