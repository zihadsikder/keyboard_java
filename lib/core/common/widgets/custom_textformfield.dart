import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../utils/constants/app_colors.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.suffixIcon,
    this.fontSize = 14,
    this.textAlign = TextAlign.start,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.prefixIcon,
    this.fillColor,
    this.maxLine = 1,
    this.radius = 150,
    this.borderSide,
  });

  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final dynamic fillColor;
  final TextAlign textAlign;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool readOnly;
  final double fontSize;
  final int maxLine;
  final double radius;
  final BorderSide? borderSide;


  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60.h,
      child: TextFormField(
        style: GoogleFonts.manrope(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w400,
          fontSize: fontSize.sp,
          height: 20 / 14,
        ),
        maxLines: maxLine,
        readOnly: readOnly,
        keyboardType: keyboardType,
        obscureText: obscureText,
        controller: controller,
        textAlign: textAlign,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          hintStyle: GoogleFonts.dmSans(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
            fontSize: fontSize.sp,
            height: 20 / 14,
          ),
          fillColor: fillColor ?? AppColors.white,
          filled: true,
          enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: AppColors.textFormFieldBorder, width: 0.5),
              borderRadius: BorderRadius.circular(radius)
          ),
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: AppColors.secondary, width: 0.5),
              borderRadius: BorderRadius.circular(radius)
          ),
          contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
        ),
        validator: validator,
        onTapOutside: (c){
          FocusScope.of(context).unfocus();
        },
      ),
    );
  }
}
