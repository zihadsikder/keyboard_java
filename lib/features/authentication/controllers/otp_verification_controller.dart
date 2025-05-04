import 'dart:async';

import 'package:flutter/material.dart';


import 'package:get/get.dart';


class OtpVerifyController extends GetxController {
  final TextEditingController otpTEController = TextEditingController();
  RxInt secondsRemaining = 300.obs;
  RxBool isClickable = false.obs;

  Timer? _timer;
  final isLoading = true.obs;
  String? email;
  String? fromScreen;
  String? accessToken;

  @override
  void onInit() {
    if (Get.arguments != null) {
      email = Get.arguments["user_email"];
      fromScreen = Get.arguments["from_screen"];
      accessToken = Get.arguments["access_token"];
    }
    super.onInit();
    _startCountdown();
  }

  void _startCountdown() {
    if (_timer != null && _timer!.isActive) {
      return;
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsRemaining.value > 0) {
        secondsRemaining.value--;
      } else {
        isClickable.value = true;
        _timer?.cancel();
      }
    });
  }

  void resetTimer() {
    secondsRemaining.value = 300;
    isClickable.value = false;
    _timer?.cancel(); // Cancel any existing timer
    _startCountdown();
  }

  String formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }
  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }


  /// Verifies the OTP entered by the user.
  void verifyOtp() async {
    // if (otpTEController.text.isEmpty || otpTEController.text.length != 6) {
    //   AppSnackBar.showCustomErrorSnackBar(
    //       title: "Error", message: 'Please enter a valid 6-digit OTP');
    //   return;
    // }
    //
    // final Map<String, dynamic> requestBody = {
    //   "email": email,
    //   'otp': int.tryParse(otpTEController.text.trim()),
    // };
    //
    // try {
    //   Get.dialog(
    //     Center(
    //       child: SpinKitFadingCircle(
    //         color: AppColors.primary,
    //         size: 50.sp,
    //       ),
    //     ),
    //     barrierDismissible: false,
    //   );
    //
    //   // API Call
    //   final response = await NetworkCaller().postRequest(
    //     AppUrls.verifyOtp,
    //     body: requestBody,
    //     token: AuthService.token,
    //   );
    //   if (response.isSuccess) {
    //     AppSnackBar.showCustomSnackBar(
    //         title: "Success",
    //         message: response.errorMessage ??'OTP verified successfully');
    //     if(fromScreen == AppRoute.signUpScreen || fromScreen == AppRoute.loginScreen) {
    //       await Get.offNamed(AppRoute.loginScreen);
    //     } else {
    //       await Get.offNamed(AppRoute.changePasswordScreen, arguments: {
    //         "access_token": accessToken,
    //       });
    //     }
    //
    //   } else {
    //     Future.delayed(
    //       const Duration(milliseconds: 300),
    //           () {
    //         AppSnackBar.showCustomErrorSnackBar(
    //             title: 'Error', message: response.errorMessage);
    //       },
    //     );}
    // } catch (e) {
    //   AppSnackBar.showCustomErrorSnackBar(
    //       title: "Error",
    //       message: 'Something went wrong. Please try again later.');
    // } finally {
    //   // Ensure dialog is closed
    //   if (Get.isDialogOpen == true) {
    //     Get.back();
    //   }
    // }
  }

  void resendOtp() async {
    // secondsRemaining.value = 300;
    // isClickable.value = false;
    // _startCountdown();
    //
    // final Map<String, dynamic> requestBody = {
    //   "email": email,
    // };
    // if (email != null) {
    //   final response = await NetworkCaller().postRequest(
    //     AppUrls.resendOtp,
    //     body: requestBody,
    //     //token: AuthService.token,
    //   );
    //   isLoading.value = false;
    //   if (response.isSuccess) {
    //     AppSnackBar.showCustomSnackBar(
    //         title: "Success",
    //         message: response.errorMessage ??  'OTP Resent successfully. Please check your email.');
    //   } else {
    //     AppSnackBar.showCustomErrorSnackBar(
    //         title: "Error",
    //         message:  response.errorMessage ?? 'Failed to send reset email. Please try again.');
    //   }
    // }
  }
}
