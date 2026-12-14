import 'package:flutter/material.dart';

class BubbleLogo extends StatelessWidget {
  const BubbleLogo({super.key, this.size = 160});
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/brand/mark.png',
    width: size,
    height: size,
    excludeFromSemantics: true,
    filterQuality: FilterQuality.high,
  );
}
