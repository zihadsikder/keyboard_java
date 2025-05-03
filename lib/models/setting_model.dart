class KeyboardSettingsModel {
  bool autoCorrect;
  bool quickPredictionInsert;
  bool showNumberRow;
  bool accentedCharacters;
  bool longPressAccents;

  KeyboardSettingsModel({
    this.autoCorrect = true,
    this.quickPredictionInsert = true,
    this.showNumberRow = false,
    this.accentedCharacters = true,
    this.longPressAccents = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'autoCorrect': autoCorrect,
      'quickPredictionInsert': quickPredictionInsert,
      'showNumberRow': showNumberRow,
      'accentedCharacters': accentedCharacters,
      'longPressAccents': longPressAccents,
    };
  }

  factory KeyboardSettingsModel.fromJson(Map<String, dynamic> json) {
    return KeyboardSettingsModel(
      autoCorrect: json['autoCorrect'] ?? true,
      quickPredictionInsert: json['quickPredictionInsert'] ?? true,
      showNumberRow: json['showNumberRow'] ?? false,
      accentedCharacters: json['accentedCharacters'] ?? true,
      longPressAccents: json['longPressAccents'] ?? false,
    );
  }
}
