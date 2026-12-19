import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';

import '../models/setting_model.dart';
import '../models/template_model.dart';
import '../models/theme_model.dart';

class StorageService {
  static const String THEMES_KEY = 'keyboard_themes';
  // static const String TEMPLATES_BOX = 'templates_box';
  static const String TEMPLATES_KEY = 'keyboard_templates';
  static const String ACTIVE_THEME_KEY = 'active_theme';
  static const String ACTIVE_TEMPLATE_KEY = 'active_template';
  static const String KEYBOARD_SETTINGS_KEY = 'keyboard_settings';
  static const String ACTIVE_THEME_ID_KEY = 'active_theme_id';


  // static Future<void> initialize() async {
  //   await Hive..ini;
  //   Hive.registerAdapter(TemplateModelAdapter()); // Register the adapter// Register SettingsModel adapter (if not already done)
  //   await Hive.openBox<TemplateModel>(TEMPLATES_BOX);
  //   await Hive.openBox<String>(ACTIVE_TEMPLATE_KEY);
  //   await Hive.openBox<KeyboardThemeModel>(THEMES_KEY);
  //   await Hive.openBox<KeyboardSettingsModel>(KEYBOARD_SETTINGS_KEY);
  // }
  /// Save themes to SharedPreferences
  static Future<void> saveThemes(List<KeyboardThemeModel> themes) async {
    final prefs = await SharedPreferences.getInstance();
    final themeJsonList = themes.map((theme) => jsonEncode(theme.toJson())).toList();
    await prefs.setStringList(THEMES_KEY, themeJsonList);
  }

  /// Load themes from SharedPreferences
  static Future<List<KeyboardThemeModel>> loadThemes() async {
    final prefs = await SharedPreferences.getInstance();
    final themeJsonList = prefs.getStringList(THEMES_KEY);

    if (themeJsonList == null || themeJsonList.isEmpty) {
      // Return default themes if none are saved
      return _getDefaultThemes();
    }

    return themeJsonList
        .map((themeJson) => KeyboardThemeModel.fromJson(jsonDecode(themeJson)))
        .toList();
  }


  /// Save templates to local storage
  static Future<void> saveTemplates(List<TemplateModel> templates) async {
    final prefs = await SharedPreferences.getInstance();
    final templatesJson = templates.map((template) => template.toJson()).toList();
    await prefs.setString(TEMPLATES_KEY, jsonEncode(templatesJson));
    // final box = Hive.box<TemplateModel>(TEMPLATES_BOX);
    // await box.clear(); // Clear existing templates
    // await box.addAll(templates);
  }

  // Load templates from local storage without default fallback
  static Future<List<TemplateModel>> loadTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templatesString = prefs.getString(TEMPLATES_KEY);

    if (templatesString == null || templatesString.isEmpty) {
      return []; // Return empty list if no templates are stored
    }

    try {
      final List<dynamic> templatesJson = jsonDecode(templatesString);
      return templatesJson.map((json) => TemplateModel.fromJson(json)).toList();
    } catch (e) {
      print('Error loading templates: $e');
      return []; // Return empty list on error
    }

  }

  // Save active theme ID
  static Future<void> saveActiveThemeId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ACTIVE_THEME_ID_KEY, id);

  }

  // Get active theme ID
  static Future<String> getActiveThemeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ACTIVE_THEME_ID_KEY) ?? _getDefaultThemes().first.id;
  }

// Save active template ID
  static Future<void> saveActiveTemplateId(String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ACTIVE_TEMPLATE_KEY, templateId);
  }

  // Get active template ID
  static Future<String> getActiveTemplateId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ACTIVE_TEMPLATE_KEY) ?? ''; // Default to no template
  }
// Save keyboard settings
  static Future<void> saveKeyboardSettings(KeyboardSettingsModel settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(KEYBOARD_SETTINGS_KEY, jsonEncode(settings.toJson()));
  }

  // Load keyboard settings
  static Future<KeyboardSettingsModel> loadKeyboardSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final String? settingsString = prefs.getString(KEYBOARD_SETTINGS_KEY);

    if (settingsString == null || settingsString.isEmpty) {
      return KeyboardSettingsModel(); // Return default settings
    }

    try {
      final Map<String, dynamic> settingsJson = jsonDecode(settingsString);
      return KeyboardSettingsModel.fromJson(settingsJson);
    } catch (e) {
      print('Error loading keyboard settings: $e');
      return KeyboardSettingsModel(); // Return default settings on error
    }
  }

  // Get default themes
  static List<KeyboardThemeModel> _getDefaultThemes() {
    return [
      KeyboardThemeModel(
        id: 'default',
        name: 'Default',
        backgroundColor: Color(0xFFEEEEEE),
        keyColor: Colors.white,
        textColor: Colors.black,
        specialKeyColor: Color(0xFFDDDDDD),
        specialKeyTextColor: Colors.black,
      ),
      KeyboardThemeModel(
        id: 'dark',
        name: 'Dark',
        backgroundColor: Color(0xFF121212),
        keyColor: Color(0xFF333333),
        textColor: Colors.white,
        specialKeyColor: Color(0xFF555555),
        specialKeyTextColor: Colors.white,
      ),
      KeyboardThemeModel(
        id: 'orange',
        name: 'Orange',
        backgroundColor: Color(0xFF5E2C04),
        keyColor: Color(0xFFFF7043),
        textColor: Colors.white,
        specialKeyColor: Color(0xFF5E2C04),
        specialKeyTextColor: Colors.white,
      ),
    ];
  }
}
