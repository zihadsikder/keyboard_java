import 'package:get/get.dart';


import 'create_template_controller.dart';

class CreateTemplateBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CreateTemplateController>(() => CreateTemplateController());
  }
}
