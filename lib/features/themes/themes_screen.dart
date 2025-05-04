import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/key_board_screen.dart';
import 'package:keyboard_java/features/themes/themes_controller.dart';

import '../../core/common/widgets/custom_text.dart';
import '../../core/utils/constants/app_colors.dart';
import '../../routes/app_pages.dart';
import '../../widgets/keyboard_preview.dart';

class ThemesScreen extends GetView<ThemesController> {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
                onTap: (){

                },
                child: Icon(Icons.arrow_back,color: Color(0xff344645),)),
            SizedBox(height: 17.h),
            CustomText(text: 'Themes', fontWeight: FontWeight.w700,
              fontSize: 32.sp,
            ),

            InkWell(
              onTap: () {
                Get.toNamed(Routes.CREATE_NEW_THEME);
                //Get.to(()=> KeyboardBackgroundScreen());
              },
              child: Container(
                margin: EdgeInsets.only(bottom: 24.h,top: 24.h),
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
            Expanded(
              child: Obx(
                    () => controller.isLoading.value
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  itemCount: controller.themes.length,
                      itemBuilder: (context, index) {
                        final theme = controller.themes[index];

                        return Obx(() {
                          final isSelected = theme.id == controller.activeThemeId.value;

                          return GestureDetector(
                            onTap: () => controller.setActiveTheme(theme.id),
                            child: Container(
                              margin: EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected ? Color(0xFFFF5C39) : Colors.transparent,
                                  width: 2,
                                ),
                                color: isSelected ? theme.backgroundColor.withOpacity(0.05) : Colors.transparent, // subtle highlight
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
      //bottomNavigationBar: BottomNavBar(currentIndex: 1),
    );
  }
}