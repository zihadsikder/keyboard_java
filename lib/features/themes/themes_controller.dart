import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';


import '../../models/theme_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';



class ThemesController extends GetxController {
  final TextEditingController nameTEController = TextEditingController();
  var themes = <KeyboardThemeModel>[].obs;
  var activeThemeId = ''.obs;
  var isLoading = false.obs;
  final profileImage = Rxn<XFile>();
  var backgroundColor = Color(0xFFEEEEEE).obs;
  var keyColor = Colors.white.obs;
  var textColor = Colors.black.obs;
  var specialKeyColor = Color(0xFFDDDDDD).obs;
  var specialKeyTextColor = Colors.black.obs;
  RxString imagePath = ''.obs;
  RxBool useBackgroundImage = false.obs;

  final ImagePicker _picker = ImagePicker();

  @override
  void onInit() {
    super.onInit();
    loadThemes();
    loadActiveTheme();
    checkBackgroundImageStatus();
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

  Future<void> checkBackgroundImageStatus() async {
    useBackgroundImage.value = await KeyboardService.hasBackgroundImage();
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, // Reduce image quality to save memory
        maxWidth: 1000,   // Limit width to reduce file size
        maxHeight: 1000,  // Limit height to reduce file size
      );

      if (image != null) {
        profileImage.value = image;
        imagePath.value = image.path;
      }
    } catch (e) {
      print('Error picking image: $e');
      Get.snackbar(
        'Error',
        'Failed to pick image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1000,
        maxHeight: 1000,
      );

      if (image != null) {
        profileImage.value = image;
        imagePath.value = image.path;
      }
    } catch (e) {
      print('Error taking photo: $e');
      Get.snackbar(
        'Error',
        'Failed to take photo: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> applyBackgroundImage() async {
    if (profileImage.value == null) return;

    isLoading.value = true;

    try {
      await KeyboardService.setKeyboardBackgroundImage(profileImage.value!);
      useBackgroundImage.value = true;
      Get.snackbar(
        'Success',
        'Background image applied to keyboard',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error applying background image: $e');
      Get.snackbar(
        'Error',
        'Failed to apply background image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> clearBackgroundImage() async {
    isLoading.value = true;

    try {
      await KeyboardService.clearKeyboardBackgroundImage();
      useBackgroundImage.value = false;
      imagePath.value = '';
      profileImage.value = null;
      Get.snackbar(
        'Success',
        'Background image removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error clearing background image: $e');
      Get.snackbar(
        'Error',
        'Failed to clear background image: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
  Future<void> setActiveTheme(String id) async {
    isLoading.value = true;
    try {
      activeThemeId.value = id;
      await StorageService.saveActiveThemeId(id);

      // Get the selected theme
      final theme = themes.firstWhere((t) => t.id == id);

      // Update the keyboard theme
      final success = await KeyboardService.updateKeyboardTheme(theme);

      if (success) {
        Get.snackbar(
          'Theme Applied',
          'The selected theme has been applied to your keyboard',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Warning',
          'Theme was saved but may not be applied immediately. Try restarting the keyboard.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      print('Error setting active theme: $e');
      Get.snackbar(
        'Error',
        'Failed to apply theme: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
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
    if (nameTEController.text.isEmpty) {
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
        name: nameTEController.text,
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

      // Apply the new theme immediately
      await setActiveTheme(newTheme.id);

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

