import 'package:flutter/services.dart';

class KeyboardServices {
  static const MethodChannel _channel = MethodChannel('com.example.custom_keyboard/keyboard');

  // Open keyboard settings
  static Future<void> openKeyboardSettings() async {
    await _channel.invokeMethod('openKeyboardSettings');
  }

  // Open overlay settings
  static Future<void> openOverlaySettings() async {
    await _channel.invokeMethod('openOverlaySettings');
  }

  // Update keyboard settings
  static Future<bool> updateKeyboardSettings({
    required String backgroundColor,
    required String keyColor,
    required String textColor,
    required String specialKeyColor,
    required String specialKeyTextColor,
  }) async {
    try {
      final result = await _channel.invokeMethod('updateKeyboardSettings', {
        'backgroundColor': backgroundColor,
        'keyColor': keyColor,
        'textColor': textColor,
        'specialKeyColor': specialKeyColor,
        'specialKeyTextColor': specialKeyTextColor,
      });
      return result ?? false;
    } catch (e) {
      print('Error updating keyboard settings: $e');
      return false;
    }
  }

  // Pick background image
  static Future<void> pickBackgroundImage() async {
    await _channel.invokeMethod('pickBackgroundImage');
  }

  // Save theme
  static Future<bool> saveTheme({
    required String name,
    required String backgroundColor,
    required String keyColor,
    required String textColor,
    required String specialKeyColor,
    required String specialKeyTextColor,
  }) async {
    try {
      final result = await _channel.invokeMethod('saveTheme', {
        'name': name,
        'backgroundColor': backgroundColor,
        'keyColor': keyColor,
        'textColor': textColor,
        'specialKeyColor': specialKeyColor,
        'specialKeyTextColor': specialKeyTextColor,
      });
      return result ?? false;
    } catch (e) {
      print('Error saving theme: $e');
      return false;
    }
  }

  // Set active theme
  static Future<bool> setActiveTheme(String themeName) async {
    try {
      final result = await _channel.invokeMethod('setActiveTheme', themeName);
      return result ?? false;
    } catch (e) {
      print('Error setting active theme: $e');
      return false;
    }
  }

  // Get active theme
  static Future<String> getActiveTheme() async {
    try {
      final result = await _channel.invokeMethod('getActiveTheme');
      return result ?? 'Default';
    } catch (e) {
      print('Error getting active theme: $e');
      return 'Default';
    }
  }
}
