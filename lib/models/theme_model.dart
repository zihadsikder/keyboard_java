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
}
