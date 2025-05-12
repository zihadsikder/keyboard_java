
import 'package:flutter/cupertino.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';

class ResetPasswordController extends GetxController{

  final TextEditingController passwordController = TextEditingController();

  void resetPassword(String token) async{

    final Map<String, dynamic> requestBody = {
      "newPassword": passwordController.text
    };

    try{
      Get.dialog(
          Center(
            child: SpinKitFadingCircle(
              size: 40.sp,
              color: AppColors.primary,
            ),
          ),
          barrierDismissible: false
      );

      final response = await NetworkCaller().postRequest(
          AppUrls.resetPassword,
          body: requestBody
      );

      if(response.isSuccess){
        if(Get.isDialogOpen == true){
          Get.back();
        }
        Get.snackbar('Success', 'Password reset successfully');
        //Get.offNamed(AppRoute.signInScreen);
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