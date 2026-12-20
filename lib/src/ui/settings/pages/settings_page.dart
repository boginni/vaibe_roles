import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_settings_components/feature_settings_components.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/user_entity.dart';
import '../../auth/routes/sign_in_route.dart';
import '../../auth/routes/sign_up_route.dart';
import '../../profile/profile_route.dart';
import '../../app/components/home_button_widget.dart';
import '../components/account_settings_component.dart';
import '../components/appearance_settings_component.dart';
import '../components/settings_failure_component.dart';
import '../controllers/settings_controller.dart';
import '../controllers/settings_store.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.controller,
    this.isTab = false,
  });

  final SettingsController controller;
  final bool isTab;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsController get controller => widget.controller;

  SettingsStore get store => controller.store;

  Settings get settings => controller.settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.load();
    });
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> onSignOut(UserEntity user) async {
    if (user.isGuest) {
      final wasConfirmed = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            content: Text(context.l10n.sign_out_of_guest_warning),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(context.l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(context.l10n.sign_out),
              ),
            ],
          );
        },
      );
      final isConfirmed = wasConfirmed ?? false;

      if (isConfirmed == false || !mounted) {
        return;
      }
    }

    final result = await controller.signOut();

    if (!mounted) {
      return;
    }

    if (result.isFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.unknown_error)),
      );
      result.failure.throwError();
    }

    context.goToRoute(SignInRoute());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.isTab ? null : const HomeButtonWidget(),
        title: Text(
          widget.isTab ? context.l10n.account : context.l10n.settings,
        ),
      ),
      body: StreamBuilder(
        stream: settings.changes,
        builder: (context, snapshot) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (settings.failure != null) const SettingsFailureComponent(),
              Expanded(
                child: ListenableBuilder(
                  listenable: store,
                  builder: (context, child) {
                    return SettingsAdaptiveView(
                      selectedId: store.selectedSection,
                      onSelect: controller.selectSection,
                      sections: _settingsSections(context),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<SettingsSectionEntity> _settingsSections(BuildContext context) {
    return [
      SettingsSectionEntity(
        id: 'account',
        title: context.l10n.account,
        icon: Icons.account_circle_outlined,
        children: [
          AccountSettingsComponent(
            user: store.user,
            onOpenProfile: () => context.pushRoute(ProfileRoute()),
            onCreateAccount: () =>
                context.pushRoute(SignUpRoute(isUpgradingGuest: true)),
            onSignOut: onSignOut,
          ),
        ],
      ),
      SettingsSectionEntity(
        id: 'appearance',
        title: context.l10n.appearance,
        icon: Icons.palette_outlined,
        children: [
          AppearanceSettingsComponent(
            themeMode: settings.get(AppearanceSettings.themeMode),
            language: settings.get(AppearanceSettings.language),
            onThemeModeChanged: controller.setThemeMode,
            onLanguageChanged: controller.setLanguage,
          ),
        ],
      ),
    ];
  }
}
