import 'package:get/get.dart';

import '../../features/authentication/controllers/forget_password_controller.dart';
import '../../features/authentication/controllers/login_controller.dart';
import '../../features/authentication/controllers/otp_verification_controller.dart';
import '../../features/authentication/controllers/sing_up_controller.dart';
import '../../features/create_template/create_template_controller.dart';
import '../../features/create_theme/create_theme_controller.dart';
import '../../features/nav_bar/controllers/nav_bar_controller.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/settings/settings_controller.dart';
import '../../features/templates/templates_controller.dart';
import '../../features/themes/themes_controller.dart';


class ControllerBinder extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(
          () => LoginController(),
      fenix: true,
    );
    Get.lazyPut<SingUpController>(
          () => SingUpController(),
      fenix: true,
    );
    Get.lazyPut<OtpVerifyController>(
          () => OtpVerifyController(),
      fenix: true,
    );
    Get.lazyPut<ForgetPasswordController>(
          () => ForgetPasswordController(),
      fenix: true,
    );
    Get.lazyPut<BottomNavController>(
          () => BottomNavController(),
      fenix: true,
    );
    Get.lazyPut<ProfileController>(
          () => ProfileController(),
      fenix: true,
    );
    Get.lazyPut<ThemesController>(
          () => ThemesController(),
      fenix: true,
    );
    Get.lazyPut<SettingsController>(
          () => SettingsController(),
      fenix: true,
    );
    Get.lazyPut<TemplatesController>(
          () => TemplatesController(),
      fenix: true,
    );
    Get.lazyPut<CreateTemplateController>(
          () => CreateTemplateController(),
      fenix: true,
    );
    Get.lazyPut<CreateThemeController>(
          () => CreateThemeController(),
      fenix: true,
    );
  }
}