import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class ProfileFailureComponent extends StatelessWidget {
  const ProfileFailureComponent({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(context.l10n.could_not_load_your_profile),
          FilledButton(
            onPressed: onRetry,
            child: Text(context.l10n.try_again),
          ),
        ],
      ),
    );
  }
}
