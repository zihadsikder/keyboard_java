import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:keyboard_java/features/themes/themes_controller.dart';

import '../../models/theme_model.dart';
import '../../routes/app_pages.dart';
import '../../widgets/keyboard_preview.dart';

class ColorThemeCreate extends GetView<ThemesController>  {
  const ColorThemeCreate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Theme'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller.nameTEController,
              decoration: InputDecoration(
                labelText: 'Theme Name',
                hintText: 'Enter theme name',
              ),
            ),
            SizedBox(height: 24),
            Obx(() => KeyboardPreview(
                  theme: KeyboardThemeModel(
                    id: 'preview',
                    name: controller.nameTEController.text.isEmpty
                        ? 'New Theme'
                        : controller.nameTEController.text,
                    backgroundColor: controller.backgroundColor.value,
                    keyColor: controller.keyColor.value,
                    textColor: controller.textColor.value,
                    specialKeyColor: controller.specialKeyColor.value,
                    specialKeyTextColor: controller.specialKeyTextColor.value,
                  ),
                )),
            SizedBox(height: 24),
            _buildColorPicker(
              'Background Color',
              controller.backgroundColor.value,
              (color) => controller.updateBackgroundColor(color),
            ),
            _buildColorPicker(
              'Key Color',
              controller.keyColor.value,
              (color) => controller.updateKeyColor(color),
            ),
            _buildColorPicker(
              'Text Color',
              controller.textColor.value,
              (color) => controller.updateTextColor(color),
            ),
            _buildColorPicker(
              'Special Key Color',
              controller.specialKeyColor.value,
              (color) => controller.updateSpecialKeyColor(color),
            ),
            _buildColorPicker(
              'Special Key Text Color',
              controller.specialKeyTextColor.value,
              (color) => controller.updateSpecialKeyTextColor(color),
            ),
            SizedBox(height: 24),
            Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          final success = await controller.saveTheme();
                          if (success) {
                            Get.offNamed(Routes.THEMES);
                          }
                        },
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: controller.isLoading.value
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text('Save Theme'),
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPicker(
    String title,
    Color currentColor,
    Function(Color) onColorChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        InkWell(
          onTap: () {
            Get.dialog(
              AlertDialog(
                title: Text(title),
                content: SingleChildScrollView(
                  child: ColorPicker(
                    pickerColor: currentColor,
                    onColorChanged: onColorChanged,
                    pickerAreaHeightPercent: 0.8,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: Text('Done'),
                  ),
                ],
              ),
            );
          },
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: currentColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade300),
            ),
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }
}