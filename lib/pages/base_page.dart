import 'package:flutter/material.dart';

class BasePage extends StatelessWidget {
  final Color backgroundColor;
  final Widget child;
  final bool withScroll;
  final bool withPadding;
  final bool withSafeAreaTop;

  const BasePage({
    super.key,
    required this.backgroundColor,
    required this.child,
    this.withScroll = true,
    this.withPadding = true,
    this.withSafeAreaTop = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Container(
        color: backgroundColor,
        child: SafeArea(
          maintainBottomViewPadding: false,
          bottom: false,
          top: withSafeAreaTop,
          child: Padding(
            padding: withPadding
                ? EdgeInsets.symmetric(
                    horizontal: MediaQuery.of(context).size.width * 0.1,
                  )
                : EdgeInsets.zero,
            child: withScroll
                ? SingleChildScrollView(
                    child: child,
                  )
                : child,
          ),
        ),
      ),
    );
  }
}
