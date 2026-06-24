import 'package:flax/theme/theme.dart';
import 'package:flutter/material.dart';

Widget headingWidget(String heading) {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(heading, style: headingStyle),
        const Icon(Icons.arrow_forward, size: 28),
      ],
    ),
  );
}
