import 'package:flutter/material.dart';
import 'package:get/get.dart';


class ForgetPasswordController extends GetxController {

  final TextEditingController passwordTEController = TextEditingController();
  final TextEditingController confirmPasswordTEController =
  TextEditingController();

  final isComPasswordVisible = false.obs;
  final isPasswordVisible = false.obs;

  final isLoading = false.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleComPasswordVisibility() {
    isComPasswordVisible.value = !isComPasswordVisible.value;
  }

  void ForgetPass() async {
    //Get.toNamed(AppRoute.referralCode);
  }
}
