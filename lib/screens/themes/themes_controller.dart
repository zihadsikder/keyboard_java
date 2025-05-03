import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../models/theme_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class ThemesController extends GetxController {
  var themes = <KeyboardThemeModel>[].obs;
  var activeThemeId = ''.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadThemes();
    loadActiveTheme();
  }

  Future<void> loadThemes() async {
    isLoading.value = true;
    try {
      themes.value = await StorageService.loadThemes();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadActiveTheme() async {
    activeThemeId.value = await StorageService.getActiveThemeId();
  }

  Future<void> setActiveTheme(String id) async {
    activeThemeId.value = id;
    await StorageService.saveActiveThemeId(id);
    
    // Get the selected theme
    final theme = themes.firstWhere((t) => t.id == id);
    
    // Update the keyboard theme
    await KeyboardService.updateKeyboardTheme(theme);
  }

  Future<void> addTheme(KeyboardThemeModel theme) async {
    themes.add(theme);
    await StorageService.saveThemes(themes);
  }

  Future<void> deleteTheme(String id) async {
    // Don't allow deleting the active theme
    if (id == activeThemeId.value) {
      Get.snackbar(
        'Cannot Delete',
        'You cannot delete the active theme',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    
    themes.removeWhere((theme) => theme.id == id);
    await StorageService.saveThemes(themes);
  }
}
