import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../shell/shell_routes.dart';

// A page opened from its own link has nothing to go back to.
class HomeButtonWidget extends StatelessWidget {
  const HomeButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: const BackButtonIcon(),
      onPressed: () => Navigator.of(context).canPop()
          ? Navigator.of(context).pop()
          : context.goToRoute(ShellRoute()),
    );
  }
}
