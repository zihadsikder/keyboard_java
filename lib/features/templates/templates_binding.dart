import 'package:get/get.dart';
import 'package:keyboard_java/features/templates/templates_controller.dart';



class TemplatesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TemplatesController>(() => TemplatesController());
  }
}
