import '../app/controllers/app_controller.dart';

class SplashController {
  final AppController appController;

  const SplashController(this.appController);

  Future<void> init() => appController.init();
}
