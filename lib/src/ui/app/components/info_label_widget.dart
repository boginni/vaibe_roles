import 'package:flutter/material.dart';

import '../extensions/context_extensions.dart';

class InfoLabelWidget extends StatelessWidget {
  const InfoLabelWidget({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final labelColor = color ?? context.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: labelColor),
        const SizedBox(width: 4),
        Text(
          text,
          style: context.textTheme.labelMedium?.copyWith(color: labelColor),
        ),
      ],
    );
  }
}
