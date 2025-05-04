import 'package:flutter/material.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../../../core/common/widgets/custom_text.dart';

class LeftText extends StatelessWidget {
  const LeftText({super.key, required this.title, this.color});

  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: CustomText(
        text: title,
        fontSize: 13.sp,
        color: color,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
