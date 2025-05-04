// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../../../core/common/widgets/custom_text.dart';
// import '../../../../core/utils/constants/app_colors.dart';
//
// class ThemeScreen extends StatelessWidget {
//   const ThemeScreen({super.key});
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
//
//                       },
//                       child: Icon(Icons.arrow_back,color: Color(0xff344645),)),
//                   SizedBox(height: 17.h),
//                   CustomText(text: 'Themes', fontWeight: FontWeight.w700,
//                     fontSize: 32.sp,
//                   ),
//
//                   InkWell(
//                     onTap: () {
//                       Get.toNamed(AppRoute.createNewThemeScreen);
//                     },
//                     child: Container(
//                       margin: EdgeInsets.only(bottom: 36.h,top: 24.h),
//                       padding: EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: AppColors.secondary,
//                         borderRadius: BorderRadius.circular(150.h),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Color(0xFFFE4F2D).withOpacity(0.30),
//                             offset: Offset(0, 5),
//                             blurRadius: 25,
//                             spreadRadius: 0,
//                           ),
//                         ],
//                       ),
//                       child: CustomText(
//                         text: 'Create New Theme',
//                         fontSize: 12.sp,
//                         color: AppColors.white,
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 32.h),
//                   CustomText(text: 'Black'),
//                   Container(
//                       child: Image.asset(ImagePath.blackKey)),
//                   SizedBox(height: 24.h),
//                   CustomText(text: 'white'),
//                   Container(
//                       child: Image.asset(ImagePath.whiteKey)),
//                   SizedBox(height: 24.h),
//                   CustomText(text: 'Red'),
//                   Container(
//                       child: Image.asset(ImagePath.redKey)),
//                 ],
//               ),
//             ),
//
//           )),
//     );
//   }
// }
