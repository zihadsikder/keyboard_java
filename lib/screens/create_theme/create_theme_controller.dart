import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/theme_model.dart';
import '../../services/storage_service.dart';

class CreateThemeController extends GetxController {
  final nameController = TextEditingController();
  
  var backgroundColor = Color(0xFFEEEEEE).obs;
  var keyColor = Colors.white.obs;
  var textColor = Colors.black.obs;
  var specialKeyColor = Color(0xFFDDDDDD).obs;
  var specialKeyTextColor = Colors.black.obs;
  
  var isLoading = false.obs;
  var themes = <KeyboardThemeModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadThemes();
  }

  @override
  void onClose() {
    nameController.dispose();
    super.onClose();
  }

  Future<void> loadThemes() async {
    themes.value = await StorageService.loadThemes();
  }

  void updateBackgroundColor(Color color) {
    backgroundColor.value = color;
  }

  void updateKeyColor(Color color) {
    keyColor.value = color;
  }

  void updateTextColor(Color color) {
    textColor.value = color;
  }

  void updateSpecialKeyColor(Color color) {
    specialKeyColor.value = color;
  }

  void updateSpecialKeyTextColor(Color color) {
    specialKeyTextColor.value = color;
  }

  Future<bool> saveTheme() async {
    if (nameController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a theme name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;
    try {
      final newTheme = KeyboardThemeModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameController.text,
        backgroundColor: backgroundColor.value,
        keyColor: keyColor.value,
        textColor: textColor.value,
        specialKeyColor: specialKeyColor.value,
        specialKeyTextColor: specialKeyTextColor.value,
      );
      
      // Add to the list
      themes.add(newTheme);
      
      // Save to storage
      await StorageService.saveThemes(themes);
      
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save theme: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
