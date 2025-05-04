import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';


import '../../core/common/widgets/app_snackbar.dart';
import '../../models/theme_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class ThemesController extends GetxController {
  var themes = <KeyboardThemeModel>[].obs;
  var activeThemeId = ''.obs;
  var isLoading = false.obs;
  final profileImage = Rxn<XFile>();
  RxString imagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadThemes();
    loadActiveTheme();
  }

  ///Method to pick image from gallery
  Future<void> pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        profileImage.value = image;
        imagePath.value = image.path;
      } else {
        AppSnackBar.showCustomErrorSnackBar(
          title: 'Error',
          message: 'No image selected.',
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image');
    }
  }
  ///Method to pick image from gallery
  Future<void> pickImageFromCamera() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        profileImage.value = image;
        imagePath.value = image.path;
      } else {
        AppSnackBar.showCustomErrorSnackBar(
          title: 'Error',
          message: 'No image selected.',
        );
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick image');
    }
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
