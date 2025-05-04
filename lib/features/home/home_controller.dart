import 'package:get/get.dart';

import '../../services/keyboard_service.dart';

class HomeController extends GetxController {
  var isKeyboardEnabled = false.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    checkKeyboardStatus();
  }

  Future<void> checkKeyboardStatus() async {
    isLoading.value = true;
    try {
      isKeyboardEnabled.value = await KeyboardService.isKeyboardEnabled();
    } finally {
      isLoading.value = false;
    }
  }

  void openInputMethodSettings() {
    KeyboardService.openInputMethodSettings();
  }
}
