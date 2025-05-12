import 'package:get/get.dart';
import 'package:keyboard_java/features/how_to_use/presentation/screen/how_to_use_screen.dart';




import '../features/authentication/presentation/screens/forgrt_password_screen.dart';
import '../features/authentication/presentation/screens/login_screen.dart';
import '../features/authentication/presentation/screens/otp_verification_screen.dart';
import '../features/authentication/presentation/screens/reset_password_screen.dart';
import '../features/authentication/presentation/screens/sing_up_screen.dart';

import '../features/templates/create_template_screen.dart';
import '../features/themes/create_theme_screen.dart';
import '../features/home/home_binding.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_binding.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash_screen/presentation/screens/splash_screen.dart';
import '../features/templates/templates_binding.dart';
import '../features/templates/templates_screen.dart';
import '../features/themes/themes_binding.dart';
import '../features/themes/themes_screen.dart';


import '../features/key_board_screen.dart';

part 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.INITIAL;

  static final routes = [
    GetPage(
      name: Routes.INITIAL,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: Routes.SIGN_UP,
      page: () => const SignUpScreen(),
    ),
    GetPage(
      name: Routes.FORGET_PASSWORD,
      page: () =>  ForgetPasswordScreen(),
    ),
    GetPage(
      name: Routes.OTP_VERIFICATION,
      page: () =>  OtpVerificationScreen(email: ''),
    ),
    // GetPage(
    //   name: Routes.RESET_PASSWORD,
    //   page: () =>  ResetPasswordScreen(),
    // ),
    GetPage(
      name: Routes.HOME,
      page: () => HomeScreen(),
      binding: HomeBinding(),
    ),
    // GetPage(
    //   name: Routes.THEMES,
    //   page: () => ThemesScreen(),
    //   binding: ThemesBinding(),
    // ),
    // GetPage(
    //   name: Routes.CREATE_NEW_THEME,
    //   page: () => CreateThemeScreen(),
    // ),
    GetPage(
      name: Routes.TEMPLATES,
      page: () => TemplatesScreen(),
      binding: TemplatesBinding(),
    ),
    GetPage(
      name: Routes.CREATE_TEMPLATE,
      page: () => CreateTemplateScreen(),
    ),
    GetPage(
      name: Routes.SETTINGS,
      page: () => SettingsScreen(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: Routes.HOW_TO_USE,
      page: () => HowToUseScreen(),
    ),
    // GetPage(
    //   name: Routes.KEYBOARD_BACKGROUND,
    //   page: () => KeyboardBackgroundScreen(),
    // ),
  ];
}
