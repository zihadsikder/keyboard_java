import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';


import '../../../../core/common/widgets/custom_submit_button.dart';

import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/common/widgets/custom_textformfield.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/icon_path.dart';
import '../../../../core/utils/constants/logo_path.dart';


import '../../../authentication/presentation/widgets/left_text.dart';
import '../../controller/profile_controller.dart';


class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: CustomText(text: 'Profile', fontWeight: FontWeight.w700),
        centerTitle: true,
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
      ),
      body: SafeArea(

        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 48.h),
                CustomText(
                  textAlign: TextAlign.center,
                  text: 'Waleed Khan',
                  fontSize: 28.sp,

                ),
                CustomText(
                  textAlign: TextAlign.center,
                  text: 'Waleedkhan650@gmail.com',
                  fontSize: 15.sp,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w400,
                ),

                InkWell(
                    onTap: () {
                      //controller;
                    },
                  child: Container(
                    margin: EdgeInsets.only(bottom: 36.h,top: 24.h),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(150.h),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFFFE4F2D).withOpacity(0.30),
                          offset: Offset(0, 5),
                          blurRadius: 25,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: CustomText(
                      text: 'Edit Profile',
                      fontSize: 12.sp,
                      color: AppColors.white,

                    ),
                  ),
                ),
                LeftText(title: 'Name'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.nameTEController,

                  hintText: '',
                  keyboardType: TextInputType.name,
                  prefixIcon: Image.asset(IconPath.person),

                ),
                SizedBox(height: 16.h),
                LeftText(title: 'Email'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.emailTEController,

                  hintText: '',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Image.asset(IconPath.email),

                ),

                SizedBox(height: 16.h),
                LeftText(title: 'Phone'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.phoneTEController,

                  hintText: '',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Image.asset(IconPath.call),

                ),
                SizedBox(height: 16.h),
                LeftText(title: 'Gender'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.genderTEController,

                  hintText: '',
                  keyboardType: TextInputType.text,
                  prefixIcon: Image.asset(IconPath.gender),

                ),
                SizedBox(height: 16.h),
                LeftText(title: 'Date of Birth'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.dobTEController,

                  hintText: '',
                  keyboardType: TextInputType.datetime,
                  prefixIcon: Image.asset(IconPath.calendar),
                ),
                SizedBox(height: 16.h),

              ],
            ),
          ),
        ),
      ),
    );
  }
}

