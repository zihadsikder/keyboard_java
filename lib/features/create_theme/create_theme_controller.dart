import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/common/widgets/app_snackbar.dart';
import '../../models/theme_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class CreateThemeController extends GetxController {
  final nameController = TextEditingController();
  final profileImage = Rxn<XFile>();
  RxString imagePath = ''.obs;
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
  Future<void> pickImage() async {
    final ImagePicker picker = ImagePicker();

    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1920,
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

  Future<void> applyBackgroundImage() async {
    if (profileImage.value == null) return;


      isLoading.value = true;


    try {
      await KeyboardService.setKeyboardBackgroundImage(profileImage.value!);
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

      isLoading.value= true;


    try {
      await KeyboardService.clearKeyboardBackgroundImage();{
        profileImage.value = null;

      Get.snackbar(
        'Success',
        'Background image removed from keyboard',
        snackPosition: SnackPosition.BOTTOM,
      );
    } }catch (e) {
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
  // void applyBackgroundImage() {
  //   if (profileImage.value == null) return;
  //   KeyboardService.setKeyboardBackgroundImage(profileImage.value!);
  // }

  void clearSelectedImage() async {
    await KeyboardService.clearKeyboardBackgroundImage();
    profileImage.value = null;
    imagePath.value = '';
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
