import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/key_board_screen.dart';
import 'package:keyboard_java/features/templates/templates_controller.dart';


import '../../core/common/widgets/custom_text.dart';
import '../../core/utils/constants/app_colors.dart';
import '../../routes/app_pages.dart';

import '../../widgets/template_list_item.dart';

class TemplatesScreen extends GetView<TemplatesController> {
  const TemplatesScreen({super.key});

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
              InkWell(
                onTap: () {},
                child: Icon(Icons.arrow_back, color: Color(0xff344645)),
              ),
              SizedBox(height: 17.h),
              CustomText(
                text: 'Templates',
                fontWeight: FontWeight.w700,
                fontSize: 32.sp,
              ),

              InkWell(
                // onTap: () {
                //   Get.toNamed(AppRoute.createTemplateScreen, arguments: '');
                //
                // },
                //onTap: () => Get.toNamed(Routes.CREATE_TEMPLATE,arguments: ''),
                onTap: (){
                  Get.to(()=> KeyboardBackgroundScreen());
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 36.h, top: 24.h),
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
                    text: 'Create New Template',
                    fontSize: 12.sp,
                    color: AppColors.white,
                  ),
                ),
              ),
              SizedBox(height: 27.h),
              Expanded(
                child: Obx(
                  () => controller.isLoading.value
                      ? Center(child: CircularProgressIndicator())
                      : ListView.builder(

                          itemCount: controller.templates.length,
                          itemBuilder: (context, index) {
                            final template = controller.templates[index];
                            return TemplateListItem(
                              template: template,
                              onTap: () {
                                // Handle template selection
                              },
                            );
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
}
