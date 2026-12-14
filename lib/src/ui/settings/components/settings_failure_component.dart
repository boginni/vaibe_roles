import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SettingsFailureComponent extends StatelessWidget {
  const SettingsFailureComponent({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          context.l10n.could_not_load_or_save_settings,
          style: TextStyle(color: colorScheme.onErrorContainer),
        ),
      ),
    );
  }
}
