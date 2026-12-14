import 'package:app_l10n/app_l10n.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/user_entity.dart';

class AccountSettingsComponent extends StatelessWidget {
  const AccountSettingsComponent({
    super.key,
    required this.user,
    required this.onOpenProfile,
    required this.onCreateAccount,
    required this.onSignOut,
  });

  final UserEntity? user;
  final VoidCallback onOpenProfile;
  final VoidCallback onCreateAccount;
  final ValueSetter<UserEntity> onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = this.user;

    return SettingsGroupComponent(
      children: [
        ActionSettingTile(
          title: l10n.application_profile,
          subtitle: l10n.data_the_extension_fills_in_applications,
          icon: Icons.badge_outlined,
          onTap: onOpenProfile,
        ),
        if (user != null && user.isGuest)
          ActionSettingTile(
            title: l10n.create_account,
            subtitle: l10n.create_an_account_to_keep_your_data,
            icon: Icons.person_add_outlined,
            onTap: onCreateAccount,
          ),
        if (user != null)
          ActionSettingTile(
            title: l10n.sign_out,
            subtitle: l10n.signed_in_as_x(
              user.isGuest ? l10n.guest : user.email,
            ),
            icon: Icons.logout,
            onTap: () => onSignOut(user),
          ),
      ],
    );
  }
}
