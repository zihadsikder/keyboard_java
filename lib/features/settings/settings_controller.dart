
import 'package:get/get.dart';
import '../../models/setting_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class SettingsController extends GetxController {
  var settings = KeyboardSettingsModel().obs;
  var isKeyboardEnabled = false.obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
    checkKeyboardStatus();
  }

  // Future<void> checkKeyboardStatus() async {
  //   isLoading.value = true;
  //   try {
  //     isKeyboardEnabled.value = await KeyboardService.isKeyboardEnabled();
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  Future<void> checkKeyboardStatus() async {
    isLoading.value = true;
    try {
      isKeyboardEnabled.value = await KeyboardService.isKeyboardEnabled();
      if (!isKeyboardEnabled.value && KeyboardService.isIOS) {
        Get.snackbar(
          'Enable Keyboard',
          'Please enable the keyboard in Settings > General > Keyboard > Keyboards > Add New Keyboard.',
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 5),
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
  void openInputMethodSettings() {
    KeyboardService.openInputMethodSettings();
  }

  Future<void> loadSettings() async {
    isLoading.value = true;
    try {
      settings.value = await StorageService.loadKeyboardSettings();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleAutoCorrect(bool value) async {
    settings.update((val) {
      val?.autoCorrect = value;
    });
    await _saveAndUpdateSettings();
  }

  Future<void> toggleQuickPredictionInsert(bool value) async {
    settings.update((val) {
      val?.quickPredictionInsert = value;
    });
    await _saveAndUpdateSettings();
  }

  Future<void> toggleNumberRow(bool value) async {
    settings.update((val) {
      val?.showNumberRow = value;
    });
    await _saveAndUpdateSettings();
  }

  Future<void> toggleAccentedCharacters(bool value) async {
    settings.update((val) {
      val?.accentedCharacters = value;
    });
    await _saveAndUpdateSettings();
  }

  Future<void> toggleLongPressAccents(bool value) async {
    settings.update((val) {
      val?.longPressAccents = value;
    });
    await _saveAndUpdateSettings();
  }

  Future<void> _saveAndUpdateSettings() async {
    isLoading.value = true;
    try {
      // Save to local storage
      await StorageService.saveKeyboardSettings(settings.value);

      // Update the keyboard service
      await KeyboardService.updateKeyboardSettings(settings.value);

      // Send a broadcast to notify the keyboard service
      await KeyboardService.sendSettingsChangedBroadcast();

      Get.snackbar(
        'Settings Updated',
        'Your keyboard settings have been updated',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error saving settings: $e');
      Get.snackbar(
        'Error',
        'Failed to update settings: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}




