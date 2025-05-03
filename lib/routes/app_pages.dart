import 'package:get/get.dart';
import 'package:keyboard_java/screens/create_template/create_template_binding.dart';
import 'package:keyboard_java/screens/create_template/create_template_screen.dart';
import 'package:keyboard_java/screens/settings/settings_binding.dart';
import 'package:keyboard_java/screens/settings/settings_screen.dart';
import 'package:keyboard_java/screens/templates/templates_screen.dart';

import '../screens/home/home_binding.dart';
import '../screens/home/home_screen.dart';
import '../screens/how_to_use/how_to_use_screen.dart';
import '../screens/key_board_screen.dart';
import '../screens/templates/templates_binding.dart';
import '../screens/themes/themes_binding.dart';
import '../screens/themes/themes_screen.dart';


part 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.HOME;

  static final routes = [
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
