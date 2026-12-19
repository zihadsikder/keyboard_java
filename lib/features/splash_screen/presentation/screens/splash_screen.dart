import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/logo_path.dart';
import '../../controllers/splash_controller.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {

    final SplashController controller = Get.put(SplashController());
    controller.navigateToHomeScreen();

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Center(
        child: Image.asset(
          LogoPath.logoFinalPng,
          width: 300,
          height: 300,
        ),
      ),
    );
  }
}
