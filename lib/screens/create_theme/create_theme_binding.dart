import 'package:get/get.dart';


import 'create_theme_controller.dart';

class CreateThemeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateThemeController>(() => CreateThemeController());
  }
}
