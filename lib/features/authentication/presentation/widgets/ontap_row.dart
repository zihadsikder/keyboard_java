import 'package:flutter/material.dart';
import '../../../../../core/utils/constants/app_colors.dart';
import '../../../../core/common/widgets/custom_text.dart';

class OnTapRow extends StatelessWidget {
  const OnTapRow({
    super.key,
    required this.onTap,
    required this.textOne,
    required this.textTwo,
  });

  final VoidCallback onTap;
  final String textOne;
  final String textTwo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CustomText(text: textOne, color: Color(0xff556463)),
        InkWell(
          onTap: onTap,
          child: CustomText(
            text: textTwo,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
          ),
        ),
      ],
    );
  }
}
