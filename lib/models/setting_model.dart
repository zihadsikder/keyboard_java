import 'package:flutter/material.dart';

class KeyboardSettingsModel {
  bool autoCorrect;
  bool quickPredictionInsert;
  bool showNumberRow;
  bool accentedCharacters;
  bool longPressAccents;
  Color? backgroundColor;
  Color? keyColor;
  Color? textColor;
  Color? specialKeyColor;
  Color? specialKeyTextColor;

  KeyboardSettingsModel({
    this.autoCorrect = true,
    this.quickPredictionInsert = true,
    this.showNumberRow = false,
    this.accentedCharacters = true,
    this.longPressAccents = false,
    this.backgroundColor,
    this.keyColor,
    this.textColor,
    this.specialKeyColor,
    this.specialKeyTextColor,
  });

  // Convert from JSON
  factory KeyboardSettingsModel.fromJson(Map<String, dynamic> json) {
    return KeyboardSettingsModel(
      autoCorrect: json['autoCorrect'] ?? true,
      quickPredictionInsert: json['quickPredictionInsert'] ?? true,
      showNumberRow: json['showNumberRow'] ?? false,
      accentedCharacters: json['accentedCharacters'] ?? true,
      longPressAccents: json['longPressAccents'] ?? false,
      backgroundColor: json['backgroundColor'] != null
          ? Color(int.parse(json['backgroundColor'], radix: 16))
          : null,
      keyColor: json['keyColor'] != null
          ? Color(int.parse(json['keyColor'], radix: 16))
          : null,
      textColor: json['textColor'] != null
          ? Color(int.parse(json['textColor'], radix: 16))
          : null,
      specialKeyColor: json['specialKeyColor'] != null
          ? Color(int.parse(json['specialKeyColor'], radix: 16))
          : null,
      specialKeyTextColor: json['specialKeyTextColor'] != null
          ? Color(int.parse(json['specialKeyTextColor'], radix: 16))
          : null,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'autoCorrect': autoCorrect,
      'quickPredictionInsert': quickPredictionInsert,
      'showNumberRow': showNumberRow,
      'accentedCharacters': accentedCharacters,
      'longPressAccents': longPressAccents,
      'backgroundColor': backgroundColor?.value.toRadixString(16),
      'keyColor': keyColor?.value.toRadixString(16),
      'textColor': textColor?.value.toRadixString(16),
      'specialKeyColor': specialKeyColor?.value.toRadixString(16),
      'specialKeyTextColor': specialKeyTextColor?.value.toRadixString(16),
    };
  }

  // Create a copy with updated values
  KeyboardSettingsModel copyWith({
    bool? autoCorrect,
    bool? quickPredictionInsert,
    bool? showNumberRow,
    bool? accentedCharacters,
    bool? longPressAccents,
    Color? backgroundColor,
    Color? keyColor,
    Color? textColor,
    Color? specialKeyColor,
    Color? specialKeyTextColor,
  }) {
    return KeyboardSettingsModel(
      autoCorrect: autoCorrect ?? this.autoCorrect,
      quickPredictionInsert: quickPredictionInsert ?? this.quickPredictionInsert,
      showNumberRow: showNumberRow ?? this.showNumberRow,
      accentedCharacters: accentedCharacters ?? this.accentedCharacters,
      longPressAccents: longPressAccents ?? this.longPressAccents,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      keyColor: keyColor ?? this.keyColor,
      textColor: textColor ?? this.textColor,
      specialKeyColor: specialKeyColor ?? this.specialKeyColor,
      specialKeyTextColor: specialKeyTextColor ?? this.specialKeyTextColor,
    );
  }
}
