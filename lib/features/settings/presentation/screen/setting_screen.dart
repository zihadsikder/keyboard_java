// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:swift_txt/core/common/widgets/custom_text.dart';
// import 'package:swift_txt/core/utils/constants/app_colors.dart';
// import 'package:swift_txt/core/utils/constants/app_sizer.dart';
//
// import '../../controller/setting controller.dart';
// import '../widgets/switch_widgets.dart';
//
// class SettingScreen extends StatelessWidget {
//    SettingScreen({super.key});
//   final SettingController controller = Get.put(SettingController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundLight,
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         title: CustomText(text: 'Settings', fontWeight: FontWeight.w700),
//         centerTitle: true,
//         backgroundColor: AppColors.backgroundLight,
//       ),
//       body: Column(
//         children: [
//           Container(
//             padding:  EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
//             margin:  EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
//             decoration: BoxDecoration(
//               color: AppColors.white,
//               borderRadius: BorderRadius.circular(15.h),
//             ),
//             child: Obx(
//               ()=> Column(
//                 spacing: 36.h,
//                 children: [
//
//                   SwitchWidgets(
//                     title: 'Aut Correct',
//                     subTitle: 'Words will be corrected to the middle prediction as you type',
//                     isSwitchOn: controller.autEnabled.value,
//                     onSwitchChanged: () {
//                       controller.autEnabled.value = !controller.autEnabled.value;
//                     },
//                   ),
//                   SwitchWidgets(
//                     title: 'Quick prediction insert',
//                     subTitle: "Tapping the spacebar will insert the middle prediction, even when you haven't entered",
//                     isSwitchOn: controller.quickEnabled.value,
//                     onSwitchChanged: () {
//                       controller.quickEnabled.value = !controller.quickEnabled.value;
//                     },
//                   ),
//                   SwitchWidgets(
//                     title: 'Number row',
//                     subTitle: 'Always show number row at the top of the keyboard',
//                     isSwitchOn: controller.numberEnabled.value,
//                     onSwitchChanged: () {
//                       controller.numberEnabled.value = !controller.numberEnabled.value;
//                     },
//                   ),
//                   SwitchWidgets(
//                     title: 'Accented characters',
//                     subTitle: 'Long-press to see all available accents',
//                     isSwitchOn: controller.accentedEnabled.value,
//                     onSwitchChanged: () {
//                       controller.accentedEnabled.value = !controller.accentedEnabled.value;
//                     },
//                   ),
//
//                 ],
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }
//
//
