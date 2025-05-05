import 'package:flutter/material.dart';

class KeyboardThemeModel {
  final String id;
  final String name;
  final Color backgroundColor;
  final Color keyColor;
  final Color textColor;
  final Color specialKeyColor;
  final Color specialKeyTextColor;

  KeyboardThemeModel({
    required this.id,
    required this.name,
    required this.backgroundColor,
    required this.keyColor,
    required this.textColor,
    required this.specialKeyColor,
    required this.specialKeyTextColor,
  });

  // Convert from JSON
  factory KeyboardThemeModel.fromJson(Map<String, dynamic> json) {
    return KeyboardThemeModel(
      id: json['id'],
      name: json['name'],
      backgroundColor: Color(int.parse(json['backgroundColor'], radix: 16)),
      keyColor: Color(int.parse(json['keyColor'], radix: 16)),
      textColor: Color(int.parse(json['textColor'], radix: 16)),
      specialKeyColor: Color(int.parse(json['specialKeyColor'], radix: 16)),
      specialKeyTextColor: Color(int.parse(json['specialKeyTextColor'], radix: 16)),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'backgroundColor': backgroundColor.value.toRadixString(16),
      'keyColor': keyColor.value.toRadixString(16),
      'textColor': textColor.value.toRadixString(16),
      'specialKeyColor': specialKeyColor.value.toRadixString(16),
      'specialKeyTextColor': specialKeyTextColor.value.toRadixString(16),
    };
  }

  // Create a copy with updated values
  KeyboardThemeModel copyWith({
    String? id,
    String? name,
    Color? backgroundColor,
    Color? keyColor,
    Color? textColor,
    Color? specialKeyColor,
    Color? specialKeyTextColor,
  }) {
    return KeyboardThemeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      keyColor: keyColor ?? this.keyColor,
      textColor: textColor ?? this.textColor,
      specialKeyColor: specialKeyColor ?? this.specialKeyColor,
      specialKeyTextColor: specialKeyTextColor ?? this.specialKeyTextColor,
    );
  }
}
