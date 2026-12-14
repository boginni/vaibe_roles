import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/components/home_button_widget.dart';
import '../components/profile_failure_component.dart';
import '../components/profile_form_component.dart';
import '../controllers/profile_controller.dart';
import '../controllers/profile_form_store.dart';
import '../controllers/profile_store.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ProfileController get controller => widget.controller;

  ProfileStore get store => controller.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (store.state is ProfileStoreInitialState) {
        controller.load();
      }
    });
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  Future<void> onSave(ProfileFormStore form) async {
    final result = await controller.save(form);

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.isSuccess
              ? context.l10n.profile_saved
              : context.l10n.could_not_save_your_profile,
        ),
      ),
    );

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const HomeButtonWidget(),
        title: Text(context.l10n.application_profile),
      ),
      body: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          return switch (state) {
            ProfileStoreInitialState() => const SizedBox.shrink(),
            ProfileStoreLoadingState() => const Center(
              child: CircularProgressIndicator(),
            ),
            ProfileStoreFailureState() => ProfileFailureComponent(
              onRetry: controller.load,
            ),
            ProfileStoreSuccessState(:final form) => ProfileFormComponent(
              form: form,
              onSave: () => onSave(form),
              onAddAnswer: () => controller.addAnswer(form),
              onRemoveAnswer: (answer) => controller.removeAnswer(form, answer),
            ),
          };
        },
      ),
    );
  }
}
