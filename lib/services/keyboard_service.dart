import 'package:flutter/services.dart';
import 'package:keyboard_java/models/theme_model.dart';
import 'package:keyboard_java/models/template_model.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

import '../models/setting_model.dart';


class KeyboardService {
  static const MethodChannel _channel = MethodChannel('com.example.custom_keyboard/keyboard');
  static const EventChannel _eventChannel = EventChannel('com.example.custom_keyboard/keyboard_events');

  /// Method to check if the keyboard is enabled in system settings
  static Future<bool> isKeyboardEnabled() async {
    try {
      final bool result = await _channel.invokeMethod('isKeyboardEnabled');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check keyboard status: ${e.message}");
      return false;
    }
  }
  /// Open keyboard settings
  static Future<void> openKeyboardSettings() async {
    await _channel.invokeMethod('openKeyboardSettings');
  }

  /// Open overlay settings
  static Future<void> openOverlaySettings() async {
    await _channel.invokeMethod('openOverlaySettings');
  }


  /// Open input method settings
  static Future<void> openInputMethodSettings() async {
    try {
      await _channel.invokeMethod('openInputMethodSettings');
    } catch (e) {
      print('Error opening input method settings: $e');
    }
  }



/// Update keyboard theme
  static Future<bool> updateKeyboardTheme(KeyboardThemeModel theme) async {
    try {
      print('Updating keyboard theme: ${theme.name}');

      // Convert colors to hex strings for passing to native code
      final result = await _channel.invokeMethod('saveTheme', {
        'name': theme.name,
        'backgroundColor': _colorToHex(theme.backgroundColor),
        'keyColor': _colorToHex(theme.keyColor),
        'textColor': _colorToHex(theme.textColor),
        'specialKeyColor': _colorToHex(theme.specialKeyColor),
        'specialKeyTextColor': _colorToHex(theme.specialKeyTextColor),
      });

      // Force a refresh of the keyboard to apply changes immediately
      await _channel.invokeMethod('forceKeyboardRefresh');

      return result ?? false;
    } catch (e) {
      print('Error updating keyboard theme: $e');
      return false;
    }
  }


  /// Update keyboard settings
  static Future<bool> updateKeyboardSettings(KeyboardSettingsModel settings) async {
    try {
      final result = await _channel.invokeMethod('updateKeyboardSettings', {
        'autoCorrect': settings.autoCorrect,
        'quickPredictionInsert': settings.quickPredictionInsert,
        'showNumberRow': settings.showNumberRow,
        'accentedCharacters': settings.accentedCharacters,
        'longPressAccents': settings.longPressAccents,
        'backgroundColor': settings.backgroundColor?.value.toRadixString(16),
        'keyColor': settings.keyColor?.value.toRadixString(16),
        'textColor': settings.textColor?.value.toRadixString(16),
        'specialKeyColor': settings.specialKeyColor?.value.toRadixString(16),
        'specialKeyTextColor': settings.specialKeyTextColor?.value.toRadixString(16),
      });
      return result ?? false;
    } catch (e) {
      print('Error updating keyboard settings: $e');
      return false;
    }
  }

  /// Method to set keyboard background image
  // static Future<void> setKeyboardBackgroundImage(XFile imageFile) async {
  //   try {
  //     // Read the image file as bytes
  //     final bytes = await imageFile.readAsBytes();
  //
  //     // Convert to base64
  //     final base64Image = base64Encode(bytes);
  //
  //     // Send to platform channel
  //     await _channel.invokeMethod('setKeyboardBackgroundImage', {
  //       'imageData': base64Image
  //     });
  //   } catch (e) {
  //     print("Error setting keyboard background image: $e");
  //     rethrow;
  //   }
  // }

  static Future<bool> setKeyboardBackgroundImage(XFile image) async {
    try {
      final bytes = await image.readAsBytes();
      final base64Image = base64Encode(bytes);

      final result = await _channel.invokeMethod('setKeyboardBackgroundImage', {
        'imageData': base64Image
      });
      return result ?? false;
    } catch (e) {
      print('Error setting keyboard background image: $e');
      return false;
    }
  }

  /// Method to clear keyboard background image
  // static Future<void> clearKeyboardBackgroundImage() async {
  //   try {
  //     await _channel.invokeMethod('clearKeyboardBackgroundImage');
  //   } catch (e) {
  //     print("Error clearing keyboard background image: $e");
  //     rethrow;
  //   }
  // }
  static Future<bool> clearKeyboardBackgroundImage() async {
    try {
      final result = await _channel.invokeMethod('clearKeyboardBackgroundImage');
      return result ?? false;
    } catch (e) {
      print('Error clearing keyboard background image: $e');
      return false;
    }
  }
  /// Method to check if keyboard has a background image
  // static Future<bool> hasBackgroundImage() async {
  //   try {
  //     final bool result = await _channel.invokeMethod('hasBackgroundImage');
  //     return result;
  //   } on PlatformException catch (e) {
  //     print("Failed to check background image status: ${e.message}");
  //     return false;
  //   }
  // }
  static Future<bool> hasBackgroundImage() async {
    try {
      final result = await _channel.invokeMethod('hasBackgroundImage');
      return result ?? false;
    } catch (e) {
      print('Error checking if keyboard has background image: $e');
      return false;
    }
  }

  /// Update keyboard templates
  static Future<bool> updateKeyboardTemplates(List<TemplateModel> templates) async {
    try {
      final List<Map<String, dynamic>> templateMaps = templates.map((template) => template.toJson()).toList();
      final result = await _channel.invokeMethod('updateKeyboardTemplates', {
        'templates': templateMaps
      });
      return result ?? false;
    } catch (e) {
      print('Error updating keyboard templates: $e');
      return false;
    }
  }

  /// Set active template
  static Future<bool> setActiveTemplate(String templateId) async {
    try {
      final result = await _channel.invokeMethod('setActiveTemplate', {
        'templateId': templateId
      });
      return result ?? false;
    } catch (e) {
      print('Error setting active template: $e');
      return false;
    }
  }

  /// Get keyboard stats
  static Future<Map<String, dynamic>> getKeyboardStats() async {
    try {
      final Map<dynamic, dynamic> result = await _channel.invokeMethod('getKeyboardStats');
      return Map<String, dynamic>.from(result);
    } catch (e) {
      print('Error getting keyboard stats: $e');
      return {};
    }
  }
  // // Pick background image
  // static Future<void> pickBackgroundImage() async {
  //   await _channel.invokeMethod('pickBackgroundImage');
  // }

  // // Save theme
  // static Future<bool> saveTheme({
  //   required String name,
  //   required String backgroundColor,
  //   required String keyColor,
  //   required String textColor,
  //   required String specialKeyColor,
  //   required String specialKeyTextColor,
  // }) async {
  //   try {
  //     final result = await _channel.invokeMethod('saveTheme', {
  //       'name': name,
  //       'backgroundColor': backgroundColor,
  //       'keyColor': keyColor,
  //       'textColor': textColor,
  //       'specialKeyColor': specialKeyColor,
  //       'specialKeyTextColor': specialKeyTextColor,
  //     });
  //     return result ?? false;
  //   } catch (e) {
  //     print('Error saving theme: $e');
  //     return false;
  //   }
  // }
  /// Helper method to convert Color to hex string
  static String _colorToHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }


  /// Set active theme
  static Future<bool> setActiveTheme(String themeName) async {
    try {
      final result = await _channel.invokeMethod('setActiveTheme', themeName);
      return result ?? false;
    } catch (e) {
      print('Error setting active theme: $e');
      return false;
    }
  }

  /// Get active theme
  static Future<String> getActiveTheme() async {
    try {
      final result = await _channel.invokeMethod('getActiveTheme');
      return result ?? 'Default';
    } catch (e) {
      print('Error getting active theme: $e');
      return 'Default';
    }
  }

  /// Listen for keyboard events
  static Stream<bool> get keyboardStatusStream {
    return _eventChannel.receiveBroadcastStream().map<bool>((dynamic event) => event as bool);
  }

}
