import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../utils/constants/app_colors.dart';

class CustomButton extends StatelessWidget {
  final VoidCallback onPressed;
  final dynamic buttonColor,
      borderColor; // Can be either Color or Gradient
  final Color buttonTextColor;
  final double radius, height;
  final FontWeight? fontWeight;
  final double? fontSize;
  final String title;


  const CustomButton({
    super.key,
    required this.onPressed,
    this.buttonColor = AppColors.secondary,
    this.buttonTextColor = AppColors.white,
    required this.title,
    this.borderColor,
    this.fontWeight,
    this.fontSize,
    this.radius = 150,
    this.height = 60,

  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: buttonColor is Gradient ? buttonColor : null,
          color: buttonColor is Color ? buttonColor : AppColors.secondary,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(
            width: 1,
            color:
            borderColor ??
                AppColors
                    .secondary,
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFFE4F2D).withOpacity(0.54),
              offset: Offset(0, 5),
              blurRadius: 25,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Center(
          child:  Text(
            title,
            style: GoogleFonts.manrope(
              color: buttonTextColor,
              fontWeight: fontWeight ?? FontWeight.w800,
              fontSize: fontSize ?? 16.sp,
              height: 20 / 16,
              letterSpacing: -0.3,
            ),
          ),
        ),
      ),
    );
  }
}
