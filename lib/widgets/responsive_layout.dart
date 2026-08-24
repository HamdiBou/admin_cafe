import 'package:flutter/material.dart';

class ResponsiveLayout {
  static bool isCompact(BuildContext context, {double breakpoint = 600}) {
    return MediaQuery.sizeOf(context).width < breakpoint;
  }

  static EdgeInsets pagePadding(
    BuildContext context, {
    double horizontal = 16,
    double compactHorizontal = 12,
    double vertical = 16,
    double breakpoint = 600,
  }) {
    return EdgeInsets.symmetric(
      horizontal: isCompact(context, breakpoint: breakpoint) ? compactHorizontal : horizontal,
      vertical: vertical,
    );
  }

  static double cardWidth(double availableWidth) {
    if (availableWidth < 360) {
      return availableWidth;
    }
    if (availableWidth < 700) {
      return (availableWidth - 12) / 2;
    }
    if (availableWidth < 1100) {
      return (availableWidth - 24) / 3;
    }
    return (availableWidth - 36) / 4;
  }
}