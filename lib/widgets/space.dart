import 'package:flutter/material.dart';

class HSpace extends StatelessWidget {
  final double space;

  const HSpace({
    super.key,
    required this.space,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: space,
      height: 0,
    );
  }
}

class VSpace extends StatelessWidget {
  final double space;

  const VSpace({
    super.key,
    required this.space,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 0,
      height: space,
    );
  }
}
