import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/features/how_to_use/presentation/screen/how_to_use_screen.dart';
import 'package:keyboard_java/screens/settings/settings_screen.dart';
import 'package:keyboard_java/screens/themes/themes_screen.dart';


import '../../../core/utils/constants/icon_path.dart';
import '../../../screens/templates/templates_screen.dart';
import '../../profile/presentation/screen/profile_screen.dart';
import '../../template/presentation/screen/templete_screen.dart';
import '../../theme/presentation/screen/theme_screen.dart';


class BottomNavController extends GetxController {
  final _selectedIndex = 0.obs;

  int get currentIndex => _selectedIndex.value;



  void changeIndex(int index) {

    _selectedIndex.value = index;
  }

  final List<Widget> screens =  [
    ThemesScreen(),
    TemplatesScreen(),
    SettingsScreen(),
    const ProfileScreen(),
    HowToUseScreen(),
  ];

  final List<String> labels = const ['Themes', 'Templates', 'Settings', 'Profile','How to use'];

  final List<String> iconPaths = [
    IconPath.theme,
    IconPath.templete,
    IconPath.setting,
    IconPath.profile,
    IconPath.use,
  ];

  void backToHome() {
    changeIndex(0);
  }
}
