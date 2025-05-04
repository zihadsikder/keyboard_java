// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:swift_txt/core/utils/constants/app_sizer.dart';
// import 'package:swift_txt/core/utils/constants/icon_path.dart';
// import 'package:swift_txt/routes/app_routes.dart';
// import '../../../../core/common/widgets/custom_text.dart';
// import '../../../../core/utils/constants/app_colors.dart';
// import '../../../nav_bar/presentation/screens/nav_bar.dart';
// import '../../controller/templete_controller.dart';
//
// class TemplateListScreen extends StatelessWidget {
//   final TemplateController controller = Get.put(TemplateController());
//
//   TemplateListScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundLight,
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.all(16),
//           child: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 InkWell(
//                   onTap: () {},
//                   child: Icon(Icons.arrow_back, color: Color(0xff344645)),
//                 ),
//                 SizedBox(height: 17.h),
//                 CustomText(
//                   text: 'Templates',
//                   fontWeight: FontWeight.w700,
//                   fontSize: 32.sp,
//                 ),
//
//                 InkWell(
//                   onTap: () {
//                     Get.toNamed(AppRoute.createTemplateScreen, arguments: '');
//                   },
//                   child: Container(
//                     margin: EdgeInsets.only(bottom: 36.h, top: 24.h),
//                     padding: EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: AppColors.secondary,
//                       borderRadius: BorderRadius.circular(150.h),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Color(0xFFFE4F2D).withOpacity(0.30),
//                           offset: Offset(0, 5),
//                           blurRadius: 25,
//                           spreadRadius: 0,
//                         ),
//                       ],
//                     ),
//                     child: CustomText(
//                       text: 'Create New Template',
//                       fontSize: 12.sp,
//                       color: AppColors.white,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 27.h),
//                 ListView.builder(
//                   itemCount: controller.templatesList.length,
//                   shrinkWrap: true,
//                   physics: NeverScrollableScrollPhysics(),
//                   itemBuilder: (BuildContext context, index) {
//                     return Column(
//                       children: [
//                         SizedBox(height: 20.h),
//                         Obx(
//                           () => TextFormField(
//                             onTap: () {
//                               controller.toggleSelectionTemplates(index);
//                             },
//                             readOnly: true,
//                             decoration: InputDecoration(
//                               filled: true,
//                               fillColor:
//                                   controller.selectedIndex.value == index
//                                       ? Color(0xffFFEDEA)
//                                       : Colors.white,
//                               hintText: controller.templatesList[index],
//                               hintStyle: TextStyle(
//                                 color:
//                                     controller.selectedIndex.value == index
//                                         ? Color(0xff012422)
//                                         : Color(0xff8A9594),
//                                 fontSize: 14.sp,
//                                 fontWeight:
//                                     controller.selectedIndex.value == index
//                                         ? FontWeight.w600
//                                         : FontWeight.w500,
//                               ),
//                               suffixIcon: GestureDetector(
//                                 onTap: () {
//                                   controller.selectedIndex.value == index
//                                       ? Get.toNamed(
//                                         AppRoute.createTemplateScreen,
//                                         arguments:
//                                             controller.templatesList[index],
//                                       )
//                                       : null;
//                                 },
//                                 child:
//                                     controller.selectedIndex.value == index
//                                         ? Icon(Icons.check_circle, size: 28)
//                                         : Image.asset(IconPath.menu, scale: 4),
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(50),
//                                 borderSide: BorderSide(
//                                   color:
//                                       controller.selectedIndex.value == index
//                                           ? Color(0xffFE4F2E)
//                                           : Colors.transparent,
//                                   width: 1,
//                                 ),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(50),
//                                 borderSide: BorderSide(
//                                   color:
//                                       controller.selectedIndex.value == index
//                                           ? Color(0xffFE4F2E)
//                                           : Colors.transparent,
//                                   width: 1,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
