import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';
import '../presentation/screens/otp_verification_screen.dart';


class ForgetPasswordController extends GetxController {

  final TextEditingController passwordTEController = TextEditingController();
  final TextEditingController confirmPasswordTEController = TextEditingController();
  final TextEditingController emailTEController = TextEditingController();

  final isComPasswordVisible = false.obs;
  final isPasswordVisible = false.obs;

  final isLoading = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleComPasswordVisibility() {
    isComPasswordVisible.value = !isComPasswordVisible.value;
  }

  void forgotPassword() async{

    final Map<String, dynamic> requestBody = {
      "email": emailTEController.text
    };

    try{
      Get.dialog(
        Center(
          child: SpinKitFadingCircle(
            color: AppColors.primary,
            size: 50.sp,
          ),
        ),
        barrierDismissible: false,
      );

      final response = await NetworkCaller().postRequest(
        AppUrls.forgotPassword,
        body: requestBody,
      );

      if(response.isSuccess){
        if(Get.isDialogOpen == true){
          Get.back();
        }
        String userId = response.responseData['data']['userId'];
        Get.to(()=> OtpVerificationScreen(email: emailTEController.text),arguments: userId);
      }else{
        AppLoggerHelper.error(response.errorMessage);
      }

    }catch(e){
      AppLoggerHelper.error("Error:  $e");
    }finally{
      if(Get.isDialogOpen == true){
        Get.back();
      }
    }
  }
}
