import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/themes/themes_controller.dart';

import '../../core/common/widgets/custom_text.dart';
import '../../core/utils/constants/app_colors.dart';
import '../../routes/app_pages.dart';
import '../../widgets/keyboard_preview.dart';
import 'color_theme_create.dart';

class ThemesScreen extends GetView<ThemesController> {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: 'Themes',
                fontWeight: FontWeight.w700,
                fontSize: 32.sp,
              ),

              InkWell(
                onTap: () {
                  Get.toNamed(Routes.CREATE_NEW_THEME);
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 12.h, top: 12.h),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.secondary,
                    borderRadius: BorderRadius.circular(150.h),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFFE4F2D).withOpacity(0.30),
                        offset: Offset(0, 5),
                        blurRadius: 25,
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                  child: CustomText(
                    text: 'Create New Theme',
                    fontSize: 12.sp,
                    color: AppColors.white,
                  ),
                ),
              ),
              // Background Image Section
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CustomText(
                          text: 'Background Image',
                          fontWeight: FontWeight.w600,
                          fontSize: 18.sp,
                        ),
                        Obx(
                          () => Switch(
                            value: controller.useBackgroundImage.value,
                            onChanged: (value) {
                              if (value) {
                                // If turning on, show image picker
                                _showImageSourceDialog(context);
                              } else {
                                // If turning off, clear background image
                                controller.clearBackgroundImage();
                              }
                            },
                            activeColor: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Obx(
                      () =>
                          controller.imagePath.value.isNotEmpty
                              ? Column(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(controller.imagePath.value),
                                      height: 120,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildActionButton(
                                        icon: Icons.camera_alt,
                                        label: 'Change',
                                        onTap:
                                            () =>
                                                _showImageSourceDialog(context),
                                      ),
                                      _buildActionButton(
                                        icon: Icons.delete,
                                        label: 'Remove',
                                        onTap:
                                            () =>
                                                controller
                                                    .clearBackgroundImage(),
                                      ),
                                    ],
                                  ),
                                ],
                              )
                              : controller.useBackgroundImage.value
                              ? Center(
                                child: TextButton.icon(
                                  icon: Icon(Icons.add_photo_alternate),
                                  label: Text('Select Background Image'),
                                  onPressed:
                                      () => _showImageSourceDialog(context),
                                ),
                              )
                              : SizedBox(),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),

              // Theme Selection Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomText(
                    text: 'Color Themes',
                    fontWeight: FontWeight.w600,
                    fontSize: 18.sp,
                  ),
                  InkWell(
                    onTap: () {
                      Get.to(() => ColorThemeCreate());
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'New',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              // Theme List
              Expanded(
                child: Obx(
                  () =>
                      controller.isLoading.value
                          ? Center(child: CircularProgressIndicator())
                          : ListView.builder(
                            itemCount: controller.themes.length,
                            itemBuilder: (context, index) {
                              final theme = controller.themes[index];
                              return Obx(() {
                                final isSelected =
                                    theme.id == controller.activeThemeId.value;
                                return GestureDetector(
                                  onTap:
                                      () => controller.setActiveTheme(theme.id),
                                  child: Container(
                                    margin: EdgeInsets.only(bottom: 16),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color:
                                            isSelected
                                                ? Color(0xFFFF5C39)
                                                : Colors.transparent,
                                        width: 2,
                                      ),
                                      color:
                                          isSelected
                                              ? theme.backgroundColor
                                                  .withOpacity(0.05)
                                              : Colors.transparent,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Row(
                                            children: [
                                              Text(
                                                theme.name,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Spacer(),
                                              if (isSelected)
                                                Icon(
                                                  Icons.check_circle,
                                                  color: Color(0xFFFF5C39),
                                                ),
                                            ],
                                          ),
                                        ),
                                        KeyboardPreview(theme: theme),
                                      ],
                                    ),
                                  ),
                                );
                              });
                            },
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.secondary),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.secondary),
            SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImageSourceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickImage().then((_) {
                    if (controller.imagePath.value.isNotEmpty) {
                      controller.applyBackgroundImage();
                    }
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickImageFromCamera().then((_) {
                    if (controller.imagePath.value.isNotEmpty) {
                      controller.applyBackgroundImage();
                    }
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
