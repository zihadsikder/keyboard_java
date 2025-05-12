import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import '../../../../core/common/widgets/custom_submit_button.dart';
import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/common/widgets/custom_textformfield.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/icon_path.dart';
import '../../../../core/utils/constants/image_path.dart';
import '../../../../core/utils/constants/logo_path.dart';
import '../../../../core/utils/validators/app_validator.dart';

import '../../../../routes/app_pages.dart';
import '../../controllers/sing_up_controller.dart';
import '../widgets/left_text.dart';
import '../widgets/ontap_row.dart';

class SignUpScreen extends GetView<SingUpController> {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: SvgPicture.asset(
                    LogoPath.logoSvg,
                    height: 67.h,
                    width: 84.w,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 33.w,
                    vertical: 16.h,
                  ),
                  child: Center(
                    child: SvgPicture.asset(ImagePath.signupSvg, height: 49.h),
                  ),
                ),
                SizedBox(height: 36.h),

                LeftText(title: 'Name'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.nameTEController,

                  hintText: '',
                  keyboardType: TextInputType.name,
                  prefixIcon: Image.asset(IconPath.person),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Name is required.';
                    }
                    return null;
                  },
                ),

                LeftText(title: 'Email'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.emailTEController,

                  hintText: '',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Image.asset(IconPath.email),
                  validator: AppValidator.validateEmail,
                ),

                SizedBox(height: 16.h),
                LeftText(title: 'Phone'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.phoneTEController,

                  hintText: '',
                  keyboardType: TextInputType.phone,
                  prefixIcon: Image.asset(IconPath.call),
                  validator: AppValidator.validatePhoneNumber,
                ),

                LeftText(title: 'Gender'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.genderTEController,

                  hintText: '',
                  keyboardType: TextInputType.text,
                  prefixIcon: Image.asset(IconPath.gender),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Gender is required.';
                    }
                    return null;
                  },
                ),

                LeftText(title: 'Date of Birth'),
                SizedBox(height: 6.h),
                CustomTextField(
                  controller: controller.dobTEController,

                  hintText: '',
                  keyboardType: TextInputType.datetime,
                  prefixIcon: Image.asset(IconPath.calendar),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Date of Birth is required.';
                    }
                    return null;
                  },
                ),

                Align(
                  alignment: Alignment.topLeft,
                  child: CustomText(
                    text: 'Password',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 6.h),
                Obx(
                  () => CustomTextField(
                    obscureText: controller.isPasswordVisible.value,
                    controller: controller.passwordTEController,

                    hintText: '',
                    prefixIcon: Image.asset(IconPath.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isPasswordVisible.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                      onPressed: controller.togglePasswordVisibility,
                    ),
                  ),
                ),
                SizedBox(height: 40.h),

                /// Button
                CustomButton(
                    onPressed: () async {
                      if(controller.nameTEController.text.isEmpty){
                        Get.snackbar('Error', 'Please enter your name');
                      }else if(controller.emailTEController.text.isEmpty){
                        Get.snackbar('Error', 'Please enter your email');
                      }else if(controller.phoneTEController.text.isEmpty){
                        Get.snackbar('Error', 'Please enter your phone number');
                      }else if(controller.genderTEController.text.isEmpty){
                        Get.snackbar('Error', 'Please enter your gender');
                      }else if(controller.dobTEController.text.isEmpty){
                        Get.snackbar('Error', 'Please enter your date of birth');
                      }else if(controller.passwordTEController.text.isEmpty){
                        Get.snackbar('Error', 'Please enter your password');
                      }else {
                        await controller.signUp();
                      }
                    },
                    title: "Sign Up"),
                SizedBox(height: 16.h),
                OnTapRow(
                  onTap: () {
                    Get.toNamed(Routes.LOGIN);
                  },
                  textOne: "Already have an account? ",
                  textTwo: 'Sign In',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

