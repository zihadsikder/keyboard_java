import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';

import '../../../core/common/widgets/app_snackbar.dart';
import '../../../core/services/Auth_service.dart';
import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';
import '../../nav_bar/presentation/screens/nav_bar.dart';

class SingUpController extends GetxController{
  final TextEditingController nameTEController = TextEditingController();
  final TextEditingController emailTEController = TextEditingController();
  final TextEditingController phoneTEController = TextEditingController();
  final TextEditingController genderTEController = TextEditingController();
  final TextEditingController dobTEController = TextEditingController();
  final TextEditingController passwordTEController = TextEditingController();

  RxString uId = ''.obs;

  final isPasswordVisible = true.obs;


  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  Future<void> signUp() async{
    try {
      Get.dialog(
          Center(
            child: SpinKitFadingCircle(
              color: AppColors.primary,
              size: 50,
            ),
          )
      );

      final Map<String, dynamic> requestBody = {
        "name" : nameTEController.text.trim(),
        "email" : emailTEController.text.trim(),
        "password" : passwordTEController.text.trim(),
        "phone" : phoneTEController.text.trim(),
        "gender" : genderTEController.text.trim(),
        "dateOfBirth" : dobTEController.text.trim(),
      };

      final response = await NetworkCaller().postRequest(
        AppUrls.register,
        body: requestBody,
      );

      if(response.isSuccess){
        String token = response.responseData['data']['accessToken'];

        if(token != null){
          await AuthService.saveToken(token);
          if(Get.isDialogOpen == true){
            Get.back();
          }
        }
        Get.offAll(() => BottomNevScreen());
      }else if(response.statusCode == 409){
        if(Get.isDialogOpen == true){
          Get.back();
        }
        AppSnackBar.showError('Email already exists. Please login or try different email.');
      }else{
        if(Get.isDialogOpen == true){
          Get.back();
        }
      }

    } catch(e){
      AppLoggerHelper.error('Error: $e');
      AppSnackBar.showError('Something went wrong while sending OTP');
    }finally{
      if(Get.isDialogOpen == true){
        Get.back();
      }
    }
  }
}

