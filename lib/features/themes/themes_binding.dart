import 'package:get/get.dart';
import 'package:keyboard_java/features/themes/themes_controller.dart';


class ThemesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ThemesController>(() => ThemesController());
  }
}
