import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';


class LoginController extends GetxController{
  final TextEditingController emailTEController = TextEditingController();
  final TextEditingController passwordEController = TextEditingController();

  final isPasswordVisible = true.obs;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void signIn() {
 //Get.offAllNamed(AppRoute.)
  }

  // @override
  // void onClose() {
  //   emailTEController.dispose();
  //   passwordEController.dispose();
  //   super.onClose();
  // }
}
