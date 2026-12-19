import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../features/themes/themes_controller.dart';
import '../models/theme_model.dart';
import '../services/keyboard_service.dart';

class KeyboardPreview extends GetView<ThemesController> {
  final KeyboardThemeModel theme;

  const KeyboardPreview({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isActive = theme.id == controller.activeThemeId.value;
// Check if keyboard is enabled on iOS
      if (isActive && GetPlatform.isIOS && !controller.isKeyboardEnabled.value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Get.snackbar(
            'Enable Keyboard',
            'Please enable the keyboard in Settings > General > Keyboard > Keyboards > Add New Keyboard.',
            snackPosition: SnackPosition.BOTTOM,
            duration: Duration(seconds: 5),
            mainButton: TextButton(
              onPressed: () => KeyboardService.openKeyboardSettings(),
              child: Text('Open Settings'),
            ),
          );
        });
      }
      return AnimatedContainer(
        duration: Duration(milliseconds: 200),
        height: 200,
        decoration: BoxDecoration(
          color: theme.backgroundColor,
          image: controller.useBackgroundImage.value && isActive && controller.imagePath.value.isNotEmpty
              ? DecorationImage(
            image: FileImage(File(controller.imagePath.value)),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          )
              : null,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isActive
              ? [
            BoxShadow(
              color: Color(0x33FF5C39),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Stack(
          children: [
            // This will show the keyboard layout
            Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildKeyboardRow(['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']),
                _buildKeyboardRow(['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L']),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSpecialKey('⇧'),
                    ..._buildKeyList(['Z', 'X', 'C', 'V', 'B', 'N', 'M']),
                    _buildSpecialKey('⌫'),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSpecialKey('123'),
                    _buildSpaceKey(),
                    _buildSpecialKey('↵'),
                  ],
                ),
                SizedBox(height: 8),
              ],
            ),

            // Add a tap overlay for better UX
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => controller.setActiveTheme(theme.id),
                  splashColor: theme.backgroundColor.withOpacity(0.3),
                  highlightColor: Colors.transparent,
                ),
              ),
            ),

            // Show "Active" indicator
            if (isActive)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFFFF5C39),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Active',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildKeyboardRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((key) => _buildKey(key)).toList(),
    );
  }

  List<Widget> _buildKeyList(List<String> keys) {
    return keys.map((key) => _buildKey(key)).toList();
  }

  Widget _buildKey(String label) {
    return Container(
      margin: EdgeInsets.all(2),
      width: 24,
      height: 32,
      decoration: BoxDecoration(
        color: theme.keyColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: theme.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey(String label) {
    return Container(
      margin: EdgeInsets.all(2),
      width: 40,
      height: 32,
      decoration: BoxDecoration(
        color: theme.specialKeyColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: theme.specialKeyTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSpaceKey() {
    return Container(
      margin: EdgeInsets.all(2),
      width: 120,
      height: 32,
      decoration: BoxDecoration(
        color: theme.specialKeyColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          'space',
          style: TextStyle(
            color: theme.specialKeyTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
