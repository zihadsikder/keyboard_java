import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/features/nav_bar/presentation/screens/nav_bar.dart';
import 'package:keyboard_java/core/services/Auth_service.dart';
import '../../authentication/presentation/screens/login_screen.dart';

class SplashController extends GetxController {
  // Flag to ensure navigation happens only once
  final _isNavigationComplete = false.obs;
  Timer? _timer; // Store the timer to cancel if needed

  @override
  void onInit() {
    super.onInit();
    if (!_isNavigationComplete.value) {
      _startSplashTimer();
    }
  }

  void _startSplashTimer() {
    // Cancel any existing timer to avoid duplicates
    _timer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _timer = Timer(const Duration(seconds: 2), () {
        navigateToHomeScreen();
      });
    });
  }

  void navigateToHomeScreen() async {
    if (_isNavigationComplete.value || Get.currentRoute == '/login' || Get.currentRoute == '/nav_bar') {
      return; // Exit if navigation is complete or already on target screen
    }

    await Future.delayed(const Duration(seconds: 1));
    if (AuthService.hasToken()) {
      log("User is logged in ${AuthService.hasToken()}");
      Get.offAll(() => BottomNevScreen(),
        transition: Transition.fade,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      Get.offAll(() => const LoginScreen(),
        transition: Transition.fade,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
    _isNavigationComplete.value = true; // Mark navigation as complete
  }

  @override
  void onClose() {
    _timer?.cancel(); // Cancel timer on close
    _isNavigationComplete.close(); // Clean up the observable
    super.onClose();
  }
}
  // void navigateToHomeScreen() async {
  //   Future.delayed(const Duration(seconds: 2));
  //   await AuthService.init();
  //
  //   //bool hasToken = AuthService.hasToken();
  //   if (AuthService.hasToken()) {
  //     Get.offAll(() => BottomNevScreen());
  //   } else {
  //     Get.offAll(() => const LoginScreen());
  //
  //   }