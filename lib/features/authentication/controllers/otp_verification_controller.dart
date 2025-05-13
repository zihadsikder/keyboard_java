import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/common/widgets/app_snackbar.dart';
import 'package:keyboard_java/core/services/Auth_service.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';
import '../presentation/screens/reset_password_screen.dart';


class OtpVerifyController extends GetxController {

  final TextEditingController otpTEController = TextEditingController();

  RxBool isClickable = false.obs;


  Future<void> verifyOtp(String userId, int otpCode) async {
    final Map<String, dynamic> requestBody = {
      'userId': userId,
      'otpCode': otpCode,
    };

    try {
      Get.dialog(
          Center(
            child: SpinKitFadingCircle(
              color: AppColors.primary,
              size: 40,
            ),
          ),
          barrierDismissible: false
      );

      final response = await NetworkCaller().postRequest(
        AppUrls.verifyOtp,
        body: requestBody,
      );

      if (response.isSuccess) {
        // Handle successful OTP verification
        AppSnackBar.showSuccess('OTP verified successfully, please reset your password.');
        // String token = 'Bearer ${AuthService.token}';
        String resetToken = response.responseData['data']['accessToken'];
        Get.off(() => ResetPasswordScreen(resetPasswordToken: resetToken));
      } else {
        // Handle failed OTP verification
        AppSnackBar.showError('OTP Verification Failed');
      }
    } catch (e) {
      AppLoggerHelper.error('Error during OTP verification: $e');
     AppSnackBar.showCustomErrorSnackBar(title: 'Error', message: 'Something went wrong. Please try again later.');
    }
  }


  //Resend otp function
  void resendOtp( String email) async {
    final Map<String, dynamic> requestBody = {

      "email": email,


    };

    try {
      Get.dialog(
        Center(
          child: SpinKitFadingCircle(
            color: AppColors.primary,
            size: 50.sp,
          ),
        ),
        barrierDismissible: false,
      );

      final response = await NetworkCaller()
          .postRequest(AppUrls.forgotPassword, body: requestBody);

      if (response.isSuccess) {
        if (Get.isDialogOpen == true) {
          Get.back();
        }
        Get.snackbar('Success!!!', 'Otp resent successfully.');


      } else {
        AppLoggerHelper.error(response.errorMessage);

      }
    } catch (e) {
      AppLoggerHelper.error('Error: $e');
    } finally {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
    }
  }
}
