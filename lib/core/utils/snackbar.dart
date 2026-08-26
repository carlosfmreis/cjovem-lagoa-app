import 'package:flutter/material.dart';

abstract final class SnackbarUtils {
  static void showSnackbar({
    required BuildContext context,
    required String message,
  }) {
    final SnackBar snackbar = SnackBar(
      content: Text(message),
      action: SnackBarAction(
        label: 'Fechar',
        textColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
      duration: const Duration(seconds: 5),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackbar);
  }
}
