import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/core/utils/constants/image_path.dart';
import '../../core/common/widgets/custom_text.dart';
import '../../core/utils/constants/app_colors.dart';
import '../../core/utils/constants/icon_path.dart';
import 'create_theme_controller.dart';
class CreateThemeScreen extends GetView<CreateThemeController> {
  const CreateThemeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
          child: Padding(padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                      onTap: (){
                        Get.back();
                      },
                      child: Icon(Icons.arrow_back,color: Color(0xff344645),)),
                  SizedBox(height: 17.h),
                  CustomText(
                    text: 'Create Theme',
                    fontWeight: FontWeight.w700,
                    fontSize: 32.sp,
                  ),
                  SizedBox(height: 17.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () {
                            controller.pickImageFromCamera();
                          },
                          child: Container(
                              height: 60.h,
                              width: double.infinity,
                              margin: EdgeInsets.only(bottom: 36.h,top: 24.h),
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
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt,color: AppColors.white,size: 24,),
                                  SizedBox(width: 12.w),
                                  CustomText(text: 'Take Image',color: Color(0xffFDFBEE),)
                                ],
                              )
                          ),
                        ),
                        SizedBox(height: 27.h),

                        Container(
                          height: 240.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xffffffff),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Obx(() {
                            final imagePath = controller.imagePath.value;
                            return Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: imagePath.isEmpty
                                  ?  Image.asset(ImagePath.keypad,fit: BoxFit.fill,width: double.infinity,)
                                  :
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.file(
                                      File(imagePath),
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                            );
                          }),
                        ),



                        SizedBox(height: 40.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 1,
                              width: 94.w,// thickness
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xffB1CAC9),
                                    Color(0xffFE4F2D).withOpacity(0.4),
                                    Color(0xffFE4F2D),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(width: 20.w),
                            CustomText(
                              text: 'OR',
                            ),
                            SizedBox(width: 20.w),
                            Container(
                              height: 1,
                              width: 94.w,// thickness
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xffB1CAC9),
                                    Color(0xffFE4F2D).withOpacity(0.4),
                                    Color(0xffFE4F2D),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 40.h),
                          ],
                        ),
                        InkWell(
                          onTap: () {
                            controller.pickImage();
                            controller.applyBackgroundImage();

                          },
                          child: Container(
                              height: 60.h,
                              width: double.infinity,
                              margin: EdgeInsets.only(bottom: 36.h,top: 24.h),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(0xffFFEDEA),
                                borderRadius: BorderRadius.circular(150.h),
                                border: Border.all(color: Color(0xffFE4F2E), width: 1),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Image.asset(IconPath.gallery,height: 24.h,width: 24.w,),
                                  SizedBox(width: 12.w),
                                  CustomText(
                                    text: 'Use image from Gallery',
                                    fontSize: 16.sp,
                                    color: Color(0xff012422),
                                  )
                                ],
                              )
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

          )),
    );
  }
}

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Create Theme'),
//         centerTitle: true,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             TextField(
//               controller: controller.nameController,
//               decoration: InputDecoration(
//                 labelText: 'Theme Name',
//                 hintText: 'Enter theme name',
//               ),
//             ),
//             SizedBox(height: 24),
//             Obx(() => KeyboardPreview(
//                   theme: KeyboardThemeModel(
//                     id: 'preview',
//                     name: controller.nameController.text.isEmpty
//                         ? 'New Theme'
//                         : controller.nameController.text,
//                     backgroundColor: controller.backgroundColor.value,
//                     keyColor: controller.keyColor.value,
//                     textColor: controller.textColor.value,
//                     specialKeyColor: controller.specialKeyColor.value,
//                     specialKeyTextColor: controller.specialKeyTextColor.value,
//                   ),
//                 )),
//             SizedBox(height: 24),
//             _buildColorPicker(
//               'Background Color',
//               controller.backgroundColor.value,
//               (color) => controller.updateBackgroundColor(color),
//             ),
//             _buildColorPicker(
//               'Key Color',
//               controller.keyColor.value,
//               (color) => controller.updateKeyColor(color),
//             ),
//             _buildColorPicker(
//               'Text Color',
//               controller.textColor.value,
//               (color) => controller.updateTextColor(color),
//             ),
//             _buildColorPicker(
//               'Special Key Color',
//               controller.specialKeyColor.value,
//               (color) => controller.updateSpecialKeyColor(color),
//             ),
//             _buildColorPicker(
//               'Special Key Text Color',
//               controller.specialKeyTextColor.value,
//               (color) => controller.updateSpecialKeyTextColor(color),
//             ),
//             SizedBox(height: 24),
//             Obx(() => ElevatedButton(
//                   onPressed: controller.isLoading.value
//                       ? null
//                       : () async {
//                           final success = await controller.saveTheme();
//                           if (success) {
//                             Get.offNamed(Routes.THEMES);
//                           }
//                         },
//                   child: Container(
//                     width: double.infinity,
//                     alignment: Alignment.center,
//                     child: controller.isLoading.value
//                         ? CircularProgressIndicator(color: Colors.white)
//                         : Text('Save Theme'),
//                   ),
//                 )),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildColorPicker(
//     String title,
//     Color currentColor,
//     Function(Color) onColorChanged,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         SizedBox(height: 8),
//         InkWell(
//           onTap: () {
//             Get.dialog(
//               AlertDialog(
//                 title: Text(title),
//                 content: SingleChildScrollView(
//                   child: ColorPicker(
//                     pickerColor: currentColor,
//                     onColorChanged: onColorChanged,
//                     pickerAreaHeightPercent: 0.8,
//                   ),
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Get.back(),
//                     child: Text('Done'),
//                   ),
//                 ],
//               ),
//             );
//           },
//           child: Container(
//             height: 50,
//             decoration: BoxDecoration(
//               color: currentColor,
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: Colors.grey.shade300),
//             ),
//           ),
//         ),
//         SizedBox(height: 16),
//       ],
//     );
//   }
// }
