import 'package:get/get.dart';

import 'package:keyboard_java/screens/themes/themes_controller.dart';

class ThemesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ThemesController>(() => ThemesController());
  }
}
