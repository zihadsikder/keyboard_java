import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:pin_code_fields/pin_code_fields.dart';


import '../../../../core/common/widgets/custom_submit_button.dart';
import '../../../../core/common/widgets/custom_text.dart';

import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/logo_path.dart';
import '../../controllers/otp_verification_controller.dart';


class OtpVerificationScreen extends GetView<OtpVerifyController> {
  OtpVerificationScreen({super.key,required this.email,});

  final String email;
  final uId = Get.arguments;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(
                child: SvgPicture.asset(
                  LogoPath.logoSvg,
                  height: 67.h,
                  width: 84.w,
                ),
              ),
              Center(
                child: CustomText(
                  textAlign: TextAlign.center,
                  text: 'Enter your\nCode?',
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              CustomText(
                textAlign: TextAlign.center,
                text: 'Enter your 4 digit code which is sent to',
                fontSize: 15.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
              CustomText(
                textAlign: TextAlign.center,
                text: 'Waleedkhan650@gmail.com',
                fontSize: 15.sp,
                color: AppColors.textPrimary,
              ),
              SizedBox(height: 36.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: PinCodeTextField(
                  appContext: context,
                  length: 4,
                 controller: controller.otpTEController,

                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(15.h),
                    fieldHeight: 60.h,
                    fieldWidth: 60.w,
                    inactiveFillColor: AppColors.secondary.withOpacity(0.1),
                    activeFillColor: AppColors.secondary.withOpacity(0.1),
                    activeColor: AppColors.secondary,
                    inactiveColor: AppColors.textSecondary,
                    selectedColor: AppColors.secondary,
                    selectedFillColor: AppColors.secondary.withOpacity(0.1),
                  ),
                  cursorColor: AppColors.textSecondary,
                  keyboardType: TextInputType.number,
                  enableActiveFill: true,
                ),
              ),

              SizedBox(height: 24.h),

              /// button
              CustomButton(
                onPressed:(){
                  final otpText = controller.otpTEController.text.trim();
                  final otpCode = int.tryParse(otpText);
                  if (otpCode != null) {
                    controller.verifyOtp(uId, otpCode);

                  }
                },
                title: "Submit Code",
              ),
              SizedBox(height: 36.h),
              InkWell(
                onTap: (){
                  controller.resendOtp(email);
                },
                child: CustomText(
                  text: 'Resend Code',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationthickness: 3,
                  decorationColor: Color(0xff035551),
                  color: Color(0xff035551),
                ),
              )
              /*
              Obx(() {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomText(
                      text:
                          controller.isClickable.value
                              ? 'Resent code in: '
                              : 'Resent code in: ${controller.formatTime(controller.secondsRemaining.value)}',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                    GestureDetector(
                      onTap:
                          controller.isClickable.value
                              ? () {
                                //controller.resendOtp(uId);

                              }
                              : null,
                      child: CustomText(
                        textOverflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        text: 'Resend!',
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color:
                            controller.isClickable.value
                                ? const Color(0xffFF6F00)
                                : Colors.transparent,
                      ),
                    ),
                  ],
                );
              }),

               */
            ],
          ),
        ),
      ),
    );
  }
}
