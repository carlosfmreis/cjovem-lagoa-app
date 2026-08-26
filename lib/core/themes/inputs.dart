import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';

abstract final class InputStyles {
  static const UnderlineInputBorder loginInputBorder = UnderlineInputBorder(
    borderSide: BorderSide(
      width: 1,
      color: Colors.white,
    ),
  );

  static const TextStyle loginTextStyle = TextStyle(
    color: Colors.white,
    fontSize: 21,
  );

  static const TextStyle noErrorStyle = TextStyle(
    color: Colors.transparent,
    fontSize: 0,
  );

  static InputDecoration loginDecoration({
    required String text,
  }) =>
      InputDecoration(
        labelText: text,
        labelStyle: loginTextStyle,
        errorStyle: noErrorStyle,
        enabledBorder: loginInputBorder,
        focusedBorder: loginInputBorder,
        errorBorder: loginInputBorder,
        focusedErrorBorder: loginInputBorder,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: 15,
        ),
        alignLabelWithHint: true,
      );

  static OutlineInputBorder normalInputBorder({
    required Color color,
  }) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide(
          color: color,
          width: 1,
        ),
      );

  static InputDecoration normalInputDecoration({
    required String text,
  }) =>
      InputDecoration(
        hintText: text,
        hintStyle: AppTextStyle.body(color: AppColors.textGray),
        helperStyle: noErrorStyle,
        filled: true,
        fillColor: Colors.white,
        border: InputStyles.normalInputBorder(color: Colors.white),
        focusedBorder: InputStyles.normalInputBorder(color: Colors.white),
        enabledBorder: InputStyles.normalInputBorder(color: Colors.white),
        errorBorder: InputStyles.normalInputBorder(color: AppColors.red),
        focusedErrorBorder: InputStyles.normalInputBorder(color: AppColors.red),
        errorStyle: noErrorStyle,
      );
}
