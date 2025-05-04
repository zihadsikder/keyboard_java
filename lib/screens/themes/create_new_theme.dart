// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
// import 'package:keyboard_java/screens/themes/themes_controller.dart';
//
// import '../../core/common/widgets/custom_text.dart';
// import '../../core/utils/constants/app_colors.dart';
// import '../../core/utils/constants/icon_path.dart';
//
// class CreateNewTheme extends StatelessWidget {
//    CreateNewTheme({super.key});
//
//    final ThemesController themeController = Get.put(ThemesController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundLight,
//       body: SafeArea(
//           child: Padding(padding: EdgeInsets.all(16),
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   InkWell(
//                       onTap: (){
//                         Get.back();
//                       },
//                       child: Icon(Icons.arrow_back,color: Color(0xff344645),)),
//                   SizedBox(height: 17.h),
//                   CustomText(
//                     text: 'Create Theme',
//                     fontWeight: FontWeight.w700,
//                     fontSize: 32.sp,
//                   ),
//                   SizedBox(height: 17.h),
//                   Container(
//                     width: double.infinity,
//                     padding: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
//                     decoration: BoxDecoration(
//                       color: AppColors.white,
//                       border: Border.all(color: Color(0xffE6EEEE),width: 1),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         InkWell(
//                           onTap: () {
//                             themeController.pickImageFromCamera();
//                           },
//                           child: Container(
//                             height: 60.h,
//                             width: double.infinity,
//                             margin: EdgeInsets.only(bottom: 36.h,top: 24.h),
//                             padding: EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: AppColors.secondary,
//                               borderRadius: BorderRadius.circular(150.h),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Color(0xFFFE4F2D).withOpacity(0.30),
//                                   offset: Offset(0, 5),
//                                   blurRadius: 25,
//                                   spreadRadius: 0,
//                                 ),
//                               ],
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(Icons.camera_alt,color: AppColors.white,size: 24,),
//                                 SizedBox(width: 12.w),
//                                 CustomText(text: 'Take Image',color: Color(0xffFDFBEE),)
//                               ],
//                             )
//                           ),
//                         ),
//                         SizedBox(height: 27.h),
//
//                         Container(
//                           height: 240.h,
//                           width: double.infinity,
//                           decoration: BoxDecoration(
//                             color: const Color(0xff1C1C1C),
//                             border: Border.all(color: const Color(0xff343434)),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: Obx(
//                                 () {
//                               final imagePath = themeController.imagePath.value;
//                               return Container(
//                                 width: double.infinity,
//                                 decoration: BoxDecoration(
//                                   color: const Color(0xff1C1C1C),
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: imagePath.isEmpty
//                                     ? const Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(Icons.image, color: Colors.grey, size: 24),
//                                     SizedBox(height: 4),
//                                     CustomText(
//                                       text: 'Upload Picture',
//                                       fontSize: 14,
//                                       color: Colors.white,
//                                     ),
//                                     CustomText(
//                                       text: 'JPE, JPEG, PNG (311×100)',
//                                       fontSize: 14,
//                                       color: Color(0xff555555),
//                                     ),
//                                   ],
//                                 )
//                                     : ClipRRect(
//                                   borderRadius: BorderRadius.circular(12),
//                                   child: Image.file(
//                                     File(imagePath),
//                                     width: double.infinity,
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//
//
//                         SizedBox(height: 40.h),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Container(
//                               height: 1,
//                               width: 94.w,// thickness
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Color(0xffB1CAC9),
//                                     Color(0xffFE4F2D).withOpacity(0.4),
//                                     Color(0xffFE4F2D),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(width: 20.w),
//                             CustomText(
//                                 text: 'OR',
//                             ),
//                             SizedBox(width: 20.w),
//                             Container(
//                               height: 1,
//                               width: 94.w,// thickness
//                               decoration: BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     Color(0xffB1CAC9),
//                                     Color(0xffFE4F2D).withOpacity(0.4),
//                                     Color(0xffFE4F2D),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(height: 40.h),
//                           ],
//                         ),
//                         InkWell(
//                           onTap: () {
//                            themeController.pickImageFromGallery();
//                           },
//                           child: Container(
//                               height: 60.h,
//                               width: double.infinity,
//                               margin: EdgeInsets.only(bottom: 36.h,top: 24.h),
//                               padding: EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: Color(0xffFFEDEA),
//                                 borderRadius: BorderRadius.circular(150.h),
//                                 border: Border.all(color: Color(0xffFE4F2E), width: 1),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Image.asset(IconPath.gallery,height: 24.h,width: 24.w,),
//                                   SizedBox(width: 12.w),
//                                   CustomText(
//                                     text: 'Use image from Gallery',
//                                     fontSize: 16.sp,
//                                     color: Color(0xff012422),
//                                   )
//                                 ],
//                               )
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 ],
//               ),
//             ),
//
//           )),
//     );
//   }
// }
