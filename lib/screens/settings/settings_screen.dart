import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:keyboard_java/screens/settings/settings_controller.dart';

import '../../widgets/bottom_nav_bar.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(
            () => controller.isLoading.value
            ? Center(child: CircularProgressIndicator())
            : Container(
          color: Color(0xFFF8F7F2), // Light cream background color
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSettingItem(
                      title: 'Auto Correct',
                      description: 'Words will be corrected to the middle prediction as you type',
                      value: controller.settings.value.autoCorrect,
                      onChanged: controller.toggleAutoCorrect,
                    ),
                    Divider(height: 32),
                    _buildSettingItem(
                      title: 'Quick prediction insert',
                      description: 'Tapping the spacebar will insert the middle prediction, even when you haven\'t entered',
                      value: controller.settings.value.quickPredictionInsert,
                      onChanged: controller.toggleQuickPrediction,
                    ),
                    Divider(height: 32),
                    _buildSettingItem(
                      title: 'Number row',
                      description: 'Always show number row at the top of the keyboard',
                      value: controller.settings.value.showNumberRow,
                      onChanged: controller.toggleNumberRow,
                    ),
                    Divider(height: 32),
                    _buildSettingItem(
                      title: 'Accented characters',
                      description: 'Long-press to see all available accents',
                      value: controller.settings.value.accentedCharacters,
                      onChanged: controller.toggleAccentedCharacters,
                    ),
                    Divider(height: 32),
                    _buildSettingItem(
                      title: 'Long-press accents',
                      description: 'Long-press to see all available accents',
                      value: controller.settings.value.longPressAccents,
                      onChanged: controller.toggleLongPressAccents,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      //bottomNavigationBar: BottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildSettingItem({
    required String title,
    required String description,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: Color(0xFFFF5C39),
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.grey[300],
        ),
      ],
    );
  }
}
