//
// import 'package:flutter/material.dart';
// import 'package:swift_txt/core/utils/constants/app_sizer.dart';
//
// import '../../../../core/common/widgets/custom_text.dart';
// import '../../../../core/utils/constants/app_colors.dart';
//
// class SwitchWidgets extends StatelessWidget {
//   const SwitchWidgets({
//     super.key,  this.isSwitchOn = false, this.onSwitchChanged, required this.title, required this.subTitle,
//   });
//   final bool isSwitchOn;
//   final VoidCallback? onSwitchChanged;
//   final String title;
//   final String subTitle;
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Flexible(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             spacing: 8,
//             children: [
//               CustomText(text: title,
//
//                 fontWeight: FontWeight.w800,
//                 color: Color(0xff556463),
//               ),
//               CustomText(text: subTitle,
//                 fontSize: 14.sp,
//                 color: Color(0xff8A9594),
//               ),
//             ],
//           ),
//
//
//         ),
//         Transform.scale(
//           scale: 0.8,
//           child: Switch(
//             value: isSwitchOn,
//             onChanged: (value) {
//               if (onSwitchChanged != null) {
//                 onSwitchChanged!();
//               }
//             },
//             activeColor: AppColors.white,
//             activeTrackColor: AppColors.secondary,
//             inactiveThumbColor: AppColors.white,
//             inactiveTrackColor:Color(0xffB0B7B7),
//
//           ),
//         )
//
//       ],
//     );
//   }
// }