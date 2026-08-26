import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';
import 'package:jovem_lagoa_app/core/themes/text_style.dart';
import 'package:jovem_lagoa_app/widgets/space.dart';

abstract final class AppDialog {
  static void show({
    required BuildContext context,
    required String title,
    String? description,
    required String action,
    required Function onAction,
    bool isError = false,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: AppColors.darkBlue.withAlpha((255.0 * 0.9).round()),
      builder: (_) => _AppDialog(
        title: title,
        description: description,
        action: action,
        onAction: onAction,
        isError: isError,
      ),
    );
  }
}

class _AppDialog extends StatelessWidget {
  final String title;
  final String? description;
  final String action;
  final Function onAction;
  final bool isError;

  const _AppDialog({
    required this.title,
    required this.description,
    required this.action,
    required this.onAction,
    required this.isError,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: 383,
        decoration: BoxDecoration(
          shape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.only(
            top: 40,
            left: 55,
            right: 55,
            bottom: 25,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                isError ? 'assets/icons/error.png' : 'assets/icons/success.png',
                width: 52,
              ),
              const VSpace(space: 32),
              Text(
                title,
                style: AppTextStyle.body(
                  color: AppColors.textGray,
                ),
                textAlign: TextAlign.center,
              ),
              if (description != null)
                Text(
                  description!,
                  style: AppTextStyle.body(
                    color: AppColors.textGray,
                  ),
                  textAlign: TextAlign.center,
                ),
              const VSpace(space: 30),
              ElevatedButton(
                onPressed: () {
                  onAction();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.red,
                  maximumSize: const Size(170, 50),
                  minimumSize: const Size(170, 50),
                  padding: EdgeInsets.zero,
                ),
                child: Text(
                  action,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
