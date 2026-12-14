import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../jobs/pages/jobs_page.dart';
import '../settings/pages/settings_page.dart';
import '../strategies/pages/strategies_page.dart';
import '../tracked_jobs/pages/tracked_jobs_page.dart';
import 'controller/shell_controller.dart';
import 'controller/shell_tab_enum.dart';

class ShellPage extends StatelessWidget {
  const ShellPage({
    required this.controller,
    super.key,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller.store,
      builder: (context, store, child) {
        final tab = store.tab;

        return Scaffold(
          body: IndexedStack(
            index: tab.index,
            children: [
              JobsPage(controller: controller.jobsController),
              TrackedJobsPage(controller: controller.trackedJobsController),
              StrategiesPage(controller: controller.strategiesController),
              SettingsPage(
                controller: controller.settingsController,
                isTab: true,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: (index) {
              controller.selectTab(ShellTabEnum.values[index]);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.work_outline),
                selectedIcon: const Icon(Icons.work),
                label: context.l10n.jobs,
              ),
              NavigationDestination(
                icon: const Icon(Icons.bookmarks_outlined),
                selectedIcon: const Icon(Icons.bookmarks),
                label: context.l10n.my_jobs,
              ),
              NavigationDestination(
                icon: const Icon(Icons.explore_outlined),
                selectedIcon: const Icon(Icons.explore),
                label: context.l10n.strategies,
              ),
              NavigationDestination(
                icon: const Icon(Icons.account_circle_outlined),
                selectedIcon: const Icon(Icons.account_circle),
                label: context.l10n.account,
              ),
            ],
          ),
        );
      },
    );
  }
}
