import 'package:get/get.dart';


import '../../models/setting_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/keyboard_services.dart';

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
    // Convert color values to hex strings with null checks
    final backgroundColorHex = settings.value.backgroundColor?.value.toRadixString(16) ?? 'ffeeeeee'; // Default color if null
    final keyColorHex = settings.value.keyColor?.value.toRadixString(16) ?? 'ffffffff'; // Default color if null
    final specialKeyColorHex = settings.value.specialKeyColor?.value.toRadixString(16) ?? 'ffdddddd'; // Default color if null
    final specialKeyTextColorHex = settings.value.specialKeyTextColor?.value.toRadixString(16) ?? 'ff000000'; // Default color if null
    final textColorHex = settings.value.textColor?.value.toRadixString(16) ?? 'ff000000'; // Default text color if null

    // Update settings in storage
    await StorageService.saveKeyboardSettings(settings.value);

    // Update the keyboard settings using KeyboardServices
    await KeyboardServices.updateKeyboardSettings(
      backgroundColor: backgroundColorHex,
      keyColor: keyColorHex,
      textColor: textColorHex,  // Assuming textColor is also a Color
      specialKeyColor: specialKeyColorHex,
      specialKeyTextColor: specialKeyTextColorHex,
    );
  }



}
