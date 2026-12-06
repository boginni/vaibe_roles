import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class StrategyCategoryHeaderWidget extends StatelessWidget {
  const StrategyCategoryHeaderWidget({
    super.key,
    required this.title,
    required this.tip,
  });

  final String title;
  final String tip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tip,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
