import 'dart:async';
import 'dart:developer';

import 'package:flutter/animation.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/features/nav_bar/presentation/screens/nav_bar.dart';

import '../../../core/services/Auth_service.dart';
import '../../authentication/presentation/screens/login_screen.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    _startSplashTimer();
  }

  void _startSplashTimer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Timer(const Duration(seconds: 2), navigateToHomeScreen);
    });
  }

  void navigateToHomeScreen() async {
    await Future.delayed(const Duration(seconds: 1));
    if (AuthService.hasToken()) {
      log("User is logged in ${AuthService.hasToken()}");
      Get.offAll(()=> BottomNevScreen());
    } else {
      Get.offAll(
            () => const LoginScreen(),
        transition: Transition.fade,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }
}