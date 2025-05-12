import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/authentication/controllers/reset_password_controller.dart';
import '../../../../core/common/widgets/custom_submit_button.dart';
import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/common/widgets/custom_textformfield.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/icon_path.dart';
import '../../../../core/utils/constants/logo_path.dart';
import '../../../../routes/app_pages.dart';
import '../../controllers/forget_password_controller.dart';
import '../widgets/left_text.dart';

class ResetPasswordScreen extends GetView<ForgetPasswordController> {
   ResetPasswordScreen({super.key, required this.resetPasswordToken,});

   final ResetPasswordController resetPasswordController = Get.put(ResetPasswordController());

   final _formKey = GlobalKey<FormState>();
   final token = Get.arguments?["token"];
   final String resetPasswordToken ;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Form(
            key: _formKey,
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
                Center(
                  child: CustomText(
                    textAlign: TextAlign.center,
                    text: 'Set your New\nPassword',
                    fontSize: 36.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                CustomText(
                  textAlign: TextAlign.center,
                  text: 'Enter your new password',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
                SizedBox(height: 36.h),


                LeftText(title: 'Password'),
                SizedBox(height: 6.h),
                Obx(
                      () => CustomTextField(
                    obscureText: controller.isPasswordVisible.value,
                    controller: resetPasswordController.passwordController,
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
                SizedBox(height: 16.h),
                LeftText(title: 'Re-Enter New Password'),
                SizedBox(height: 6.h),
                Obx(
                      () => CustomTextField(
                    obscureText: controller.isComPasswordVisible.value,
                    controller: resetPasswordController.newPasswordController,
                    hintText: '',
                    prefixIcon: Image.asset(IconPath.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        controller.isComPasswordVisible.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                      onPressed: controller.toggleComPasswordVisibility,
                    ),
                  ),
                ),

                SizedBox(height: 40.h),

                /// button
                CustomButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      resetPasswordController.resetPassword(resetPasswordToken);
                    }
                  },
                  title: "Save Password",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
