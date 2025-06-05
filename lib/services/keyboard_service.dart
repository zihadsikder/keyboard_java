import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' as foundation; // For platform checks
import '../models/theme_model.dart';
import '../models/template_model.dart';
import '../models/setting_model.dart';

class KeyboardService {
  static const MethodChannel _channel = MethodChannel('com.example.custom_keyboard/keyboard');
  static const EventChannel _eventChannel = EventChannel('com.example.custom_keyboard/keyboard_events');

  // Helper to determine the platform
  static bool get isIOS => foundation.defaultTargetPlatform == TargetPlatform.iOS;
  static bool get isAndroid => foundation.defaultTargetPlatform == TargetPlatform.android;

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

  /// Open overlay settings (Android-specific, iOS doesn't need this)
  static Future<void> openOverlaySettings() async {
    if (isAndroid) {
      await _channel.invokeMethod('openOverlaySettings');
    } else {
      print('Overlay settings are not applicable on iOS');
    }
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
  // static Future<bool> updateKeyboardTheme(KeyboardThemeModel theme) async {
  //   try {
  //     print('Updating keyboard theme: ${theme.name}');
  //
  //     // Prepare theme data for both platforms
  //     final themeData = {
  //       'name': theme.name,
  //       'backgroundColor': _colorToHex(theme.backgroundColor),
  //       'keyColor': _colorToHex(theme.keyColor),
  //       'textColor': _colorToHex(theme.textColor),
  //       'specialKeyColor': _colorToHex(theme.specialKeyColor),
  //       'specialKeyTextColor': _colorToHex(theme.specialKeyTextColor),
  //     };
  //
  //     // For iOS, use the simplified method; for Android, use saveTheme
  //     if (isIOS) {
  //       await _channel.invokeMethod('updateKeyboardTheme', themeData);
  //     } else {
  //       final result = await _channel.invokeMethod('saveTheme', themeData);
  //       if (result != true) return false;
  //     }
  //
  //     // Force a refresh of the keyboard to apply changes immediately
  //     await _channel.invokeMethod('forceKeyboardRefresh');
  //
  //     return true;
  //   } catch (e) {
  //     print('Error updating keyboard theme: $e');
  //     return false;
  //   }
  // }
  /// Update keyboard theme
  static Future<bool> updateKeyboardTheme(KeyboardThemeModel theme) async {
    try {
      print('Updating keyboard theme: ${theme.name}');

      // Prepare theme data
      final themeData = {
        'name': theme.name,
        'backgroundColor': _colorToHex(theme.backgroundColor),
        'keyColor': _colorToHex(theme.keyColor),
        'textColor': _colorToHex(theme.textColor),
        'specialKeyColor': _colorToHex(theme.specialKeyColor),
        'specialKeyTextColor': _colorToHex(theme.specialKeyTextColor),
      };

      // Use saveTheme for both platforms
      final result = await _channel.invokeMethod('saveTheme', themeData);
      if (result != true) return false;

      // Force a refresh of the keyboard to apply changes immediately
      await _channel.invokeMethod('forceKeyboardRefresh');

      return true;
    } catch (e) {
      print('Error updating keyboard theme: $e');
      return false;
    }
  }
  /// Update keyboard settings
  static Future<bool> updateKeyboardSettings(KeyboardSettingsModel settings) async {
    try {
      final settingsData = {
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
      };

      final result = await _channel.invokeMethod('updateKeyboardSettings', settingsData);

      // Send broadcast for Android to notify keyboard service
      if (isAndroid) {
        await sendSettingsChangedBroadcast();
      }

      return result ?? false;
    } catch (e) {
      print('Error updating keyboard settings: $e');
      return false;
    }
  }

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

  static Future<bool> clearKeyboardBackgroundImage() async {
    try {
      final result = await _channel.invokeMethod('clearKeyboardBackgroundImage');
      return result ?? false;
    } catch (e) {
      print('Error clearing keyboard background image: $e');
      return false;
    }
  }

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
      print('Updating keyboard templates: ${templates.length} templates');

      // Convert templates to a format that can be passed to native code
      final List<Map<String, dynamic>> templateMaps = templates.map((template) => {
        'id': template.id,
        'name': template.name,
        'description': template.description,
        'created_at': template.createdAt.toString(),
      }).toList();

      // Send templates to native code
      await _channel.invokeMethod('updateKeyboardTemplates', {
        'templates': templateMaps
      });

      // Force a refresh to apply changes immediately
      await _channel.invokeMethod('forceKeyboardRefresh');

      return true;
    } catch (e) {
      print('Error updating keyboard templates: $e');
      return false;
    }
  }

  /// Set active template
  static Future<bool> setActiveTemplate(String templateId) async {
    try {
      print('Setting active template: $templateId');

      // Send active template ID to native code
      await _channel.invokeMethod('setActiveTemplate', {
        'templateId': templateId
      });

      // Force a refresh to apply changes immediately
      await _channel.invokeMethod('forceKeyboardRefresh');

      // Send a broadcast to notify the keyboard service (Android-specific)
      if (isAndroid) {
        await _channel.invokeMethod('sendTemplateBroadcast', {
          'templateId': templateId
        });
      }

      return true;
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

  /// Send settings changed broadcast (Android-specific)
  static Future<void> sendSettingsChangedBroadcast() async {
    try {
      await _channel.invokeMethod('sendSettingsChangedBroadcast');
    } catch (e) {
      print('Error sending settings changed broadcast: $e');
    }
  }
}