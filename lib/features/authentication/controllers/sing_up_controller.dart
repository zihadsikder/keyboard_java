import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SingUpController extends GetxController{
  final TextEditingController nameTEController = TextEditingController();
  final TextEditingController emailTEController = TextEditingController();
  final TextEditingController phoneTEController = TextEditingController();
  final TextEditingController genderTEController = TextEditingController();
  final TextEditingController dobTEController = TextEditingController();
  final TextEditingController passwordTEController = TextEditingController();


  final isPasswordVisible = true.obs;


  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }



  @override
  void onClose() {
    nameTEController.dispose();
    emailTEController.dispose();
    passwordTEController.dispose();

    super.onClose();
  }
}

