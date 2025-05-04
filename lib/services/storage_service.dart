import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';

import '../models/setting_model.dart';
import '../models/template_model.dart';
import '../models/theme_model.dart';

class StorageService {
  static const String THEMES_KEY = 'keyboard_themes';
  static const String TEMPLATES_KEY = 'keyboard_templates';
  static const String ACTIVE_THEME_KEY = 'active_theme';
  static const String ACTIVE_TEMPLATE_KEY = 'active_template';
  static const String KEYBOARD_SETTINGS_KEY = 'keyboard_settings';

  // Save themes to local storage
  static Future<void> saveThemes(List<KeyboardThemeModel> themes) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> themesJson = themes.map((theme) => {
      'id': theme.id,
      'name': theme.name,
      'backgroundColor': theme.backgroundColor.value,
      'keyColor': theme.keyColor.value,
      'textColor': theme.textColor.value,
      'specialKeyColor': theme.specialKeyColor.value,
      'specialKeyTextColor': theme.specialKeyTextColor.value,
    }).toList();
    
    await prefs.setString(THEMES_KEY, jsonEncode(themesJson));
  }

  // Load themes from local storage
  static Future<List<KeyboardThemeModel>> loadThemes() async {
    final prefs = await SharedPreferences.getInstance();
    final String? themesString = prefs.getString(THEMES_KEY);
    
    if (themesString == null || themesString.isEmpty) {
      return _getDefaultThemes();
    }
    
    try {
      final List<dynamic> themesJson = jsonDecode(themesString);
      return themesJson.map((json) => KeyboardThemeModel(
        id: json['id'],
        name: json['name'],
        backgroundColor: Color(json['backgroundColor']),
        keyColor: Color(json['keyColor']),
        textColor: Color(json['textColor']),
        specialKeyColor: Color(json['specialKeyColor']),
        specialKeyTextColor: Color(json['specialKeyTextColor']),
      )).toList();
    } catch (e) {
      print('Error loading themes: $e');
      return _getDefaultThemes();
    }
  }

  // Save templates to local storage
  static Future<void> saveTemplates(List<TemplateModel> templates) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> templatesJson = templates.map((template) => template.toJson()).toList();
    
    await prefs.setString(TEMPLATES_KEY, jsonEncode(templatesJson));
  }

  // Load templates from local storage
  static Future<List<TemplateModel>> loadTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final String? templatesString = prefs.getString(TEMPLATES_KEY);
    
    if (templatesString == null || templatesString.isEmpty) {
      return _getDefaultTemplates();
    }
    
    try {
      final List<dynamic> templatesJson = jsonDecode(templatesString);
      return templatesJson.map((json) => TemplateModel.fromJson(json)).toList();
    } catch (e) {
      print('Error loading templates: $e');
      return _getDefaultTemplates();
    }
  }

  // Save active theme ID
  static Future<void> saveActiveThemeId(String themeId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ACTIVE_THEME_KEY, themeId);
  }

  // Get active theme ID
  static Future<String> getActiveThemeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ACTIVE_THEME_KEY) ?? 'light'; // Default to light theme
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
  // Default themes
  static List<KeyboardThemeModel> _getDefaultThemes() {
    return [
      KeyboardThemeModel(
        id: 'light',
        name: 'Light',
        backgroundColor: Color(0xFFEEEEEE),
        keyColor: Colors.white,
        textColor: Colors.black,
        specialKeyColor: Color(0xFFDDDDDD),
        specialKeyTextColor: Colors.black,
      ),
      KeyboardThemeModel(
        id: 'dark',
        name: 'Dark',
        backgroundColor: Color(0xFF1E1E1E),
        keyColor: Color(0xFF2D2D2D),
        textColor: Colors.white,
        specialKeyColor: Color(0xFF3D3D3D),
        specialKeyTextColor: Colors.white,
      ),
      KeyboardThemeModel(
        id: 'orange',
        name: 'Orange',
        backgroundColor: Color(0xFF5A2C00),
        keyColor: Color(0xFFFF5C39),
        textColor: Colors.white,
        specialKeyColor: Color(0xFF8A4500),
        specialKeyTextColor: Colors.white,
      ),
    ];
  }

  // Default templates
  static List<TemplateModel> _getDefaultTemplates() {
    return [
      TemplateModel(
        id: '1',
        name: 'I will be late, see you at the...',
        description: 'Default template for assistance',
        createdAt: DateTime.now().subtract(Duration(days: 2)),
      ),
      TemplateModel(
        id: '2',
        name: "I'm sorry, you are right...",
        description: 'Template for problem-solving',
        createdAt: DateTime.now().subtract(Duration(days: 1)),
      ),
      TemplateModel(
        id: '3',
        name: 'Love you too, take care...',
        description: 'Template for explanations',
        createdAt: DateTime.now(),
      ),
      TemplateModel(
        id: '4',
        name: 'Thanks alot...',
        description: 'Template for explanations',
        createdAt: DateTime.now(),
      ),
      TemplateModel(
        id: '5',
        name: "That's what I was trying to say...",
        description: 'Template for explanations',
        createdAt: DateTime.now(),
      ),
      TemplateModel(
        id: '6',
        name: 'You were right all along...',
        description: 'Template for explanations',
        createdAt: DateTime.now(),
      ),
      TemplateModel(
        id: '7',
        name: 'That was a genuine LOL moment...',
        description: 'Template for explanations',
        createdAt: DateTime.now(),
      ),
    ];
  }
}
