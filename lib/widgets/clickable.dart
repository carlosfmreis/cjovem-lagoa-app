import 'package:flutter/material.dart';
import 'package:jovem_lagoa_app/core/themes/colors.dart';

class Clickable extends StatelessWidget {
  final Function onTap;
  final Widget child;

  const Clickable({
    super.key,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          onTap();
        },
        splashColor: AppColors.lightGray.withAlpha((255.0 * 0.15).round()),
        highlightColor: AppColors.lightGray.withAlpha((255.0 * 0.1).round()),
        child: child,
      ),
    );
  }
}
