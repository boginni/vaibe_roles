import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../shell/shell_route.dart';

/// A back button that goes to [ShellRoute] when nothing is behind.
///
/// QUIRK: a page opened from its own link has nothing to go back to.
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
