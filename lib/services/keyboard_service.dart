import 'package:flutter/services.dart';
import 'package:keyboard_java/models/theme_model.dart';
import 'package:keyboard_java/models/template_model.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

import '../models/setting_model.dart';

class KeyboardService {
  static const MethodChannel _channel = MethodChannel('com.example.custom_keyboard/keyboard');
  static const EventChannel _eventChannel = EventChannel('com.example.custom_keyboard/keyboard_events');

  // Method to check if the keyboard is enabled in system settings
  static Future<bool> isKeyboardEnabled() async {
    try {
      final bool result = await _channel.invokeMethod('isKeyboardEnabled');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check keyboard status: ${e.message}");
      return false;
    }
  }

  // Method to open Android's input method settings
  static Future<void> openInputMethodSettings() async {
    try {
      await _channel.invokeMethod('openInputMethodSettings');
    } on PlatformException catch (e) {
      print("Failed to open input method settings: ${e.message}");
    }
  }

  // Method to update keyboard theme
  static Future<void> updateKeyboardTheme(KeyboardThemeModel theme) async {
    try {
      await _channel.invokeMethod('updateKeyboardTheme', {
        'id': theme.id,
        'name': theme.name,
        'backgroundColor': theme.backgroundColor.value,
        'keyColor': theme.keyColor.value,
        'textColor': theme.textColor.value,
        'specialKeyColor': theme.specialKeyColor.value,
        'specialKeyTextColor': theme.specialKeyTextColor.value,
      });
    } on PlatformException catch (e) {
      print("Failed to update keyboard theme: ${e.message}");
      throw e;
    }
  }

  // Method to set keyboard background image
  static Future<void> setKeyboardBackgroundImage(XFile imageFile) async {
    try {
      // Read the image file as bytes
      final bytes = await imageFile.readAsBytes();

      // Convert to base64
      final base64Image = base64Encode(bytes);

      // Send to platform channel
      await _channel.invokeMethod('setKeyboardBackgroundImage', {
        'imageData': base64Image
      });
    } catch (e) {
      print("Error setting keyboard background image: $e");
      rethrow;
    }
  }

  // Method to clear keyboard background image
  static Future<void> clearKeyboardBackgroundImage() async {
    try {
      await _channel.invokeMethod('clearKeyboardBackgroundImage');
    } catch (e) {
      print("Error clearing keyboard background image: $e");
      rethrow;
    }
  }

  // Method to check if keyboard has a background image
  static Future<bool> hasBackgroundImage() async {
    try {
      final bool result = await _channel.invokeMethod('hasBackgroundImage');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check background image status: ${e.message}");
      return false;
    }
  }

  // Method to update keyboard templates
  static Future<void> updateKeyboardTemplates(List<TemplateModel> templates) async {
    try {
      final List<Map<String, dynamic>> templateMaps = templates.map((template) => template.toJson()).toList();
      await _channel.invokeMethod('updateKeyboardTemplates', {'templates': templateMaps});
    } on PlatformException catch (e) {
      print("Failed to update keyboard templates: ${e.message}");
    }
  }

  // Method to set the active template
  static Future<void> setActiveTemplate(String templateId) async {
    try {
      await _channel.invokeMethod('setActiveTemplate', {'templateId': templateId});
    } on PlatformException catch (e) {
      print("Failed to set active template: ${e.message}");
    }
  }

  // Method to update keyboard settings
  static Future<void> updateKeyboardSettings(KeyboardSettingsModel settings) async {
    try {
      await _channel.invokeMethod('updateKeyboardSettings', settings.toJson());
    } on PlatformException catch (e) {
      print("Failed to update keyboard settings: ${e.message}");
    }
  }

  // Method to get keyboard usage statistics
  static Future<Map<String, dynamic>> getKeyboardStats() async {
    try {
      final Map<dynamic, dynamic> result = await _channel.invokeMethod('getKeyboardStats');
      return Map<String, dynamic>.from(result);
    } on PlatformException catch (e) {
      print("Failed to get keyboard stats: ${e.message}");
      return {};
    }
  }

  // Listen for keyboard events (when the keyboard is shown/hidden)
  static Stream<bool> get keyboardStatusStream {
    return _eventChannel.receiveBroadcastStream().map<bool>((dynamic event) => event as bool);
  }
}
