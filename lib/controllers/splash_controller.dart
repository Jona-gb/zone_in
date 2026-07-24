import 'package:get/get.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import '../views/main_wrapper_view.dart';
import '../views/login_view.dart';
import 'auth_controller.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    FlutterNativeSplash.remove();
    _navigateToNext();
  }

  void _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 3));
    final authController = Get.find<AuthController>();
    
    if (authController.isLoggedIn) {
      Get.offAll(() => const MainWrapperView());
    } else {
      Get.offAll(() => const LoginView());
    }
  }
}
