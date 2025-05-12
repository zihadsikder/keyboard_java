import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';


import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';
import '../presentation/screens/reset_password_screen.dart';


class OtpVerifyController extends GetxController {

  final TextEditingController otpTEController = TextEditingController();

  var otp = ''.obs;
  RxBool isClickable = false.obs;


  void verifyOtp(String uId) async{
    var otp1 = int.tryParse(otp.toString());


    final Map<String, dynamic> requestBody = {
      "userId" : uId,
      "otpCode": otp1

    };
    AppLoggerHelper.debug(otpTEController.text);

    try{
      Get.dialog(
          Center(
            child: SpinKitFadingCircle(
              color: AppColors.primary,
              size: 40.sp,
            ),
          ),
          barrierDismissible: false
      );

      final response = await NetworkCaller().postRequest(
          AppUrls.verifyOtp,
          body: requestBody
      );
      log('Response is : ${response.responseData['data']['accessToken']}');
      if(response.isSuccess){

        String? token = response.responseData['data']['accessToken'];
        log('Token Is: $token');
        if(Get.isDialogOpen == true){
          Get.back();
        }
        await Get.offAll(ResetPasswordScreen(),arguments: {"token" : token});

      }else{
        AppLoggerHelper.error(response.errorMessage);
      }
    }catch(e){
      AppLoggerHelper.error('Error: $e');
    }finally{
      if(Get.isDialogOpen == true){
        Get.back();
      }

    }
  }

}
