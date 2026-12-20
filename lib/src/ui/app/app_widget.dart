import 'dart:ui' show AppExitResponse;

import 'package:flutter/material.dart';
import 'package:app_design_system/app_design_system.dart';
import 'package:app_l10n/app_l10n.dart';

import 'controllers/app_controller.dart';
import 'extensions/appearance_settings_extensions.dart';
import 'material_theme_factory.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  final theme = const MaterialThemeFactory();

  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(
      onHide: widget.controller.saveSettings,
      onExitRequested: onExitRequested,
    );
  }

  Future<AppExitResponse> onExitRequested() async {
    await widget.controller.saveSettings();

    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  ThemeData get lightTheme => theme.getTheme(
    ThemeData.light(useMaterial3: true),
  );

  ThemeData get darkTheme => theme.getTheme(
    ThemeData.dark(useMaterial3: true),
  );

  @override
  Widget build(BuildContext context) {
    final settings = widget.controller.settings;

    return StreamBuilder(
      stream: settings.changes,
      builder: (context, snapshot) {
        return MaterialApp.router(
          onGenerateTitle: (context) {
            return context.l10n.app_title;
          },
          locale: settings.locale,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: settings.themeMode,
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          routerConfig: widget.controller.appRoutes.routes,
          builder: (context, child) {
            return ThemeRegistry(
              lightTheme: lightTheme,
              darkTheme: darkTheme,
              child: child ?? const Offstage(),
            );
          },
        );
      },
    );
  }
}
