import 'package:get/get.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import '../views/main_wrapper_view.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    FlutterNativeSplash.remove();
    _navigateToHome();
  }

  void _navigateToHome() async {
    await Future.delayed(const Duration(seconds: 3));
    Get.offAll(() => const MainWrapperView());
  }
}
