import 'package:flutter/material.dart';

abstract final class AppTextStyle {
  static TextStyle pageTitle({
    required Color color,
  }) {
    return TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      color: color,
      decoration: TextDecoration.none,
      height: 1.2,
    );
  }

  static TextStyle body({
    required Color color,
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return TextStyle(
      fontSize: 19,
      fontWeight: fontWeight,
      color: color,
      decoration: TextDecoration.none,
      height: 1.2,
    );
  }
}
