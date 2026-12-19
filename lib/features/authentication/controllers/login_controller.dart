import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/features/nav_bar/presentation/screens/nav_bar.dart';

import '../../../core/common/widgets/app_snackbar.dart';
import '../../../core/services/Auth_service.dart';
import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';


class LoginController extends GetxController{
  final TextEditingController emailTEController = TextEditingController();
  final TextEditingController passwordEController = TextEditingController();

  final isPasswordVisible = true.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  // void signIn() {
  //   Get.offAll(()=> BottomNevScreen());
  // }

  Future<void> signIn() async{
    // Input validation
    String email = emailTEController.text.trim();
    String password = passwordEController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      AppSnackBar.showError('Email and password cannot be empty.');
      return;
    }
    try{
      Get.dialog(
          Center(
            child: SpinKitFadingCircle(
              color: AppColors.primary,
              size: 40,
            ),
          ),
          barrierDismissible: false
      );

      final Map<String, String> requestBody = {
        "email": email,
        "password": password,
      };

      final response = await NetworkCaller().postRequest(AppUrls.login, body: requestBody);

      if(response.isSuccess){
        String token = response.responseData['data']['accessToken'];

        if (token != null) {
          await AuthService.saveToken(token);
          if (Get.isDialogOpen == true) {
            Get.back();
          }
          log('the response is ${response.responseData}');
          log('the token is $token');
          Get.offAll(()=> BottomNevScreen());
        }

       Get.offAll(()=> BottomNevScreen());
      }else{
        if(Get.isDialogOpen == true){
          Get.back();
        }
        AppSnackBar.showError(response.errorMessage);
      }

    }catch(e){
      AppLoggerHelper.error('Error $e');
    }finally{
      if(Get.isDialogOpen == true){
        Get.back();
      }
    }
  }


}
