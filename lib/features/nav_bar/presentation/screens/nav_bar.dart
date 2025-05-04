import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';

import '../../../../core/utils/constants/app_colors.dart';

import '../../controllers/nav_bar_controller.dart';
class BottomNevScreen extends StatelessWidget {
  const BottomNevScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final navController = Get.find<BottomNavController>();
    return Scaffold(
      body: Obx(() {
        return navController.screens[navController.currentIndex];
      }),
      bottomNavigationBar: Obx(() {
        return BottomNavigationBar(
          backgroundColor: Colors.white,
          currentIndex: navController.currentIndex,
          selectedItemColor: AppColors.secondary,
          unselectedItemColor: const  Color(0xff8A9594),
          showUnselectedLabels: true,
          onTap: navController.changeIndex,
          items: List.generate(navController.labels.length, (index) {
            return BottomNavigationBarItem(
              backgroundColor: AppColors.primary,
              icon: SvgPicture.asset(
                navController.iconPaths[index],
                height: 20.h,
                width: 20.w,
                fit: BoxFit.fill,
                color: navController.currentIndex == index
                    ? AppColors.secondary
                    : Color(0xff8A9594),
              ),
              label: navController.labels[index],
              tooltip: navController.labels[index],
            );
          }),
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 11.sp,
            color: AppColors.secondary,
          ),
          unselectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 11.sp,
            color:  Color(0xff8A9594),
          ),
        );
      }),
    );
  }
}

