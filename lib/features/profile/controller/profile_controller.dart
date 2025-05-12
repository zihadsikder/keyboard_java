import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileController extends GetxController{
  final TextEditingController nameTEController = TextEditingController();
  final TextEditingController emailTEController = TextEditingController();
  final TextEditingController phoneTEController = TextEditingController();
  final TextEditingController genderTEController = TextEditingController();
  final TextEditingController dobTEController = TextEditingController();



  @override
  void onClose() {
    nameTEController.dispose();
    emailTEController.dispose();
    phoneTEController.dispose();
    genderTEController.dispose();
    dobTEController.dispose();
    super.onClose();
  }
}

