import 'dart:ui'; // Required for Color

class KeyboardSettingsModel {
  bool autoCorrect;
  bool quickPredictionInsert;
  bool showNumberRow;
  bool accentedCharacters;
  bool longPressAccents;

  // Add theme-related properties
  Color? backgroundColor;
  Color? keyColor;
  Color? specialKeyColor;
  Color? specialKeyTextColor;
  Color? textColor; // Add this line

  KeyboardSettingsModel({
    this.autoCorrect = true,
    this.quickPredictionInsert = true,
    this.showNumberRow = false,
    this.accentedCharacters = true,
    this.longPressAccents = false,
    this.backgroundColor,
    this.keyColor,
    this.specialKeyColor,
    this.specialKeyTextColor,
    this.textColor, // Add this line
  });

  Map<String, dynamic> toJson() {
    return {
      'autoCorrect': autoCorrect,
      'quickPredictionInsert': quickPredictionInsert,
      'showNumberRow': showNumberRow,
      'accentedCharacters': accentedCharacters,
      'longPressAccents': longPressAccents,
      'backgroundColor': backgroundColor?.value ?? 0xFFEEEEEE,
      'keyColor': keyColor?.value ?? 0xFFFFFFFF,
      'specialKeyColor': specialKeyColor?.value ?? 0xFFDDDDDD,
      'specialKeyTextColor': specialKeyTextColor?.value ?? 0xFF000000,
      'textColor': textColor?.value ?? 0xFF000000, // Add this line
    };
  }

  factory KeyboardSettingsModel.fromJson(Map<String, dynamic> json) {
    return KeyboardSettingsModel(
      autoCorrect: json['autoCorrect'] ?? true,
      quickPredictionInsert: json['quickPredictionInsert'] ?? true,
      showNumberRow: json['showNumberRow'] ?? false,
      accentedCharacters: json['accentedCharacters'] ?? true,
      longPressAccents: json['longPressAccents'] ?? false,
      backgroundColor: json['backgroundColor'] != null ? Color(json['backgroundColor']) : null,
      keyColor: json['keyColor'] != null ? Color(json['keyColor']) : null,
      specialKeyColor: json['specialKeyColor'] != null ? Color(json['specialKeyColor']) : null,
      specialKeyTextColor: json['specialKeyTextColor'] != null ? Color(json['specialKeyTextColor']) : null,
      textColor: json['textColor'] != null ? Color(json['textColor']) : null, // Add this line
    );
  }
}
