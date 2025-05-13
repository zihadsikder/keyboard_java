
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:keyboard_java/core/common/widgets/app_snackbar.dart';
import 'package:keyboard_java/core/services/Auth_service.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';
import '../presentation/screens/login_screen.dart';

class ResetPasswordController extends GetxController{

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();

  void resetPassword(String resetPasswordToken) async {
    final Map<String, dynamic> requestBody = {
      "newPassword": passwordController.text.trim()
    };

    try {
      Get.dialog(
        Center(
          child: SpinKitFadingCircle(
            size: 40.sp,
            color: AppColors.primary,
          ),
        ),
        barrierDismissible: false,
      );

      if (passwordController.text != newPasswordController.text) {
        if (Get.isDialogOpen == true) Get.back();
        Get.snackbar('Error', 'Passwords do not match');
        return;
      }

      final response = await http.post(
        Uri.parse(AppUrls.resetPassword),
        headers: {
          'Authorization': 'Bearer $resetPasswordToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (Get.isDialogOpen == true) Get.back();

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        final success = responseBody['success'] == true;

        if (success) {
          Get.snackbar('Success', 'Password reset successfully');
          Get.offAll(() => LoginScreen());
        } else {
          Get.snackbar('Error', responseBody['message'] ?? 'Unknown error');
        }
      } else {
        final errorResponse = jsonDecode(response.body);
        Get.snackbar('Error', errorResponse['message'] ?? 'Server error');
      }
    } catch (e) {
      if (Get.isDialogOpen == true) Get.back();
      AppLoggerHelper.error('Exception: $e');
      Get.snackbar('Error', 'Something went wrong');
    }
  }

}