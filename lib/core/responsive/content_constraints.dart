import 'package:flutter/material.dart';

abstract final class ContentConstraints {
  static const double readableMaxWidth = 720;
  static const double formMaxWidth = 480;
  static const double pageMaxWidth = 1180;

  static EdgeInsets pagePadding(double width) {
    if (width >= 840) {
      return const EdgeInsets.symmetric(horizontal: 40, vertical: 32);
    }
    if (width >= 600) {
      return const EdgeInsets.symmetric(horizontal: 28, vertical: 24);
    }
    return const EdgeInsets.symmetric(horizontal: 20, vertical: 20);
  }
}
