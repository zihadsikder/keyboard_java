import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/nav_bar/presentation/screens/nav_bar.dart';

import '../../../../core/common/widgets/custom_submit_button.dart';
import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/common/widgets/custom_textformfield.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/icon_path.dart';
import '../../../../core/utils/constants/image_path.dart';
import '../../../../core/utils/constants/logo_path.dart';
import '../../../../core/utils/validators/app_validator.dart';

import '../../../../routes/app_pages.dart';
import '../../controllers/login_controller.dart';
import '../widgets/left_text.dart';
import '../widgets/ontap_row.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height,
              ),
              child: IntrinsicHeight(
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
                      padding: EdgeInsets.only(
                        left: 48.w,
                        right: 48.w,
                        top: 16.h,
                        bottom: 6.h,
                      ),
                      child: Center(
                        child: SvgPicture.asset(ImagePath.signInSvg, height: 49.h),
                      ),
                    ),
                    CustomText(
                      textAlign: TextAlign.center,
                      text: 'Enter your credentials to login',
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 36.h),
                    LeftText(title: 'Email'),
                    SizedBox(height: 6.h),
                    CustomTextField(
                      controller: controller.emailTEController,
                      hintText: 'Enter Your Email',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Image.asset(IconPath.email),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email is required.';
                        } else {
                          return AppValidator.validateEmail(value);
                        }
                      },
                    ),
                    SizedBox(height: 16.h),
                    LeftText(title: 'Password'),
                    SizedBox(height: 6.h),
                    Obx(
                      () => CustomTextField(
                        obscureText: controller.isPasswordVisible.value,
                        controller: controller.passwordEController,
                        hintText: 'Enter Your Password',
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
                
                    Align(
                      alignment: Alignment.topRight,
                      child: InkWell(
                        onTap: () {
                          Get.toNamed(Routes.FORGET_PASSWORD);
                        },
                        child: CustomText(
                          text: 'Forgot Password?',
                          color: AppColors.textPrimary,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    SizedBox(height: 40.h),
                
                    /// button
                    CustomButton(
                      onPressed: () async{
                        await controller.signIn();
                      },
                      title: "Sign in",
                    ),
                    const Spacer(),
                    OnTapRow(
                      onTap: () {
                        Get.toNamed(Routes.SIGN_UP);
                      },
                      textOne: "Don’t have an account? ",
                      textTwo: 'Create Now',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
