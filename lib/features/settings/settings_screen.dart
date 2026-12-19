import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/common/widgets/custom_submit_button.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/settings/settings_controller.dart';

import '../../core/common/widgets/custom_text.dart';

import '../../core/utils/constants/app_colors.dart';

class SettingsScreen extends GetView<SettingsController> {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: CustomText(text: 'Settings', fontWeight: FontWeight.w700),
        centerTitle: true,
        backgroundColor: AppColors.backgroundLight,

      ),
      body: Obx(
            () => controller.isLoading.value
            ? Center(child: CircularProgressIndicator())
            : Container(
          color: AppColors.backgroundLight, // Light cream background color
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.h),
              ),
              color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 36.h,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            text:'Keyboard Status',
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,

                          ),
                          if (!controller.isKeyboardEnabled.value)
                            CustomButton(
                              radius: 8.h,
                                height: 30.h,

                                onPressed: (){ controller.openInputMethodSettings();}, title: 'Enable!>')


                        ],
                      ),

                      Row(
                        children: [
                          Icon(
                            controller.isKeyboardEnabled.value
                                ? Icons.check_circle
                                : Icons.error,
                            color: controller.isKeyboardEnabled.value
                                ? Colors.green
                                : Colors.red,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.isKeyboardEnabled.value
                                  ? 'Your custom keyboard is enabled'
                                  : 'Your custom keyboard is not enabled',
                              style: TextStyle(
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),


                  
                      _buildSettingItem(
                        title: 'Auto Correct',
                        description: 'Words will be corrected to the middle prediction as you type',
                        value: controller.settings.value.autoCorrect,
                        onChanged: controller.toggleAutoCorrect,
                      ),
                  
                      _buildSettingItem(
                        title: 'Quick prediction insert',
                        description: 'Tapping the spacebar will insert the middle prediction, even when you haven\'t entered',
                        value: controller.settings.value.quickPredictionInsert,
                        //onChanged: controller.toggleQuickPrediction,
                        onChanged: controller.toggleQuickPredictionInsert,
                      ),
                  
                      _buildSettingItem(
                        title: 'Number row',
                        description: 'Always show number row at the top of the keyboard',
                        value: controller.settings.value.showNumberRow,
                        onChanged: controller.toggleNumberRow,
                      ),
                  
                      _buildSettingItem(
                        title: 'Accented characters',
                        description: 'Long-press to see all available accents',
                        value: controller.settings.value.accentedCharacters,
                        onChanged: controller.toggleAccentedCharacters,
                      ),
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
      ),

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
              CustomText(text: title,

                fontWeight: FontWeight.w800,
                color: Color(0xff556463),
              ),
              SizedBox(height: 4.h),
              CustomText(text: description,
                fontSize: 14.sp,
                color: Color(0xff8A9594),
              ),
            ],
          ),
        ),
        Transform.scale(
          scale: 0.8,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: Color(0xFFFF5C39),
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: Colors.grey[300],
          ),
        ),
      ],
    );
  }
}
