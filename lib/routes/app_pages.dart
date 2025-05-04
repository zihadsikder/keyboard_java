import 'package:get/get.dart';
import 'package:keyboard_java/features/how_to_use/presentation/screen/how_to_use_screen.dart';

import 'package:keyboard_java/screens/home/home_binding.dart';
import 'package:keyboard_java/screens/home/home_screen.dart';
import 'package:keyboard_java/screens/settings/settings_binding.dart';
import 'package:keyboard_java/screens/settings/settings_screen.dart';
import 'package:keyboard_java/screens/templates/templates_binding.dart';
import 'package:keyboard_java/screens/templates/templates_screen.dart';
import 'package:keyboard_java/screens/create_template/create_template_binding.dart';
import 'package:keyboard_java/screens/create_template/create_template_screen.dart';
import 'package:keyboard_java/screens/themes/themes_binding.dart';
import 'package:keyboard_java/screens/themes/themes_screen.dart';


import '../features/authentication/presentation/screens/forgrt_password_screen.dart';
import '../features/authentication/presentation/screens/login_screen.dart';
import '../features/authentication/presentation/screens/otp_verification_screen.dart';
import '../features/authentication/presentation/screens/reset_password_screen.dart';
import '../features/authentication/presentation/screens/sing_up_screen.dart';

import '../features/splash_screen/presentation/screens/splash_screen.dart';
import '../screens/create_theme/create_theme_screen.dart';

import '../screens/key_board_screen.dart';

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
      page: () => const ForgetPasswordScreen(),
    ),
    GetPage(
      name: Routes.OTP_VERIFICATION,
      page: () => const OtpVerificationScreen(),
    ),
    GetPage(
      name: Routes.RESET_PASSWORD,
      page: () => const ResetPasswordScreen(),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => HomeScreen(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.THEMES,
      page: () => ThemesScreen(),
      binding: ThemesBinding(),
    ),
    GetPage(
      name: Routes.CREATE_NEW_THEME,
      page: () => CreateThemeScreen(),
    ),
    GetPage(
      name: Routes.TEMPLATES,
      page: () => TemplatesScreen(),
      binding: TemplatesBinding(),
    ),
    GetPage(
      name: Routes.CREATE_TEMPLATE,
      page: () => CreateTemplateScreen(),
      binding: CreateTemplateBinding(),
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
    GetPage(
      name: Routes.KEYBOARD_BACKGROUND,
      page: () => KeyboardBackgroundScreen(),
    ),
  ];
}
