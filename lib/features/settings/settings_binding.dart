import 'package:get/get.dart';
import 'package:keyboard_java/features/settings/settings_controller.dart';



class SettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
