import 'package:get/get.dart';


import '../../models/setting_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class SettingsController extends GetxController {
  var settings = KeyboardSettingsModel().obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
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

  Future<void> toggleQuickPrediction(bool value) async {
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
    await StorageService.saveKeyboardSettings(settings.value);
    await KeyboardService.updateKeyboardSettings(settings.value);
  }
}
