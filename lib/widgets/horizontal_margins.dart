import 'package:flutter/material.dart';

class AppHorizontalMargins extends StatelessWidget {
  final Widget child;

  const AppHorizontalMargins({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width * 0.1,
      ),
      child: child,
    );
  }
}
