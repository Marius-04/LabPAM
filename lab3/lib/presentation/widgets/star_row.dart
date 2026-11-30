import 'package:flutter/material.dart';

import '../../core/theme.dart';

class StarRow extends StatelessWidget {
  const StarRow({super.key, this.filled = 5, this.size = 18});

  final int filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(
          i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: kGreen,
          size: size,
        ),
      ),
    );
  }
}
