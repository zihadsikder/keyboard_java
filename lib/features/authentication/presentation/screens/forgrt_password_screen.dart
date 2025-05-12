import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import '../../../../core/common/widgets/custom_submit_button.dart';
import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/common/widgets/custom_textformfield.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/icon_path.dart';
import '../../../../core/utils/constants/logo_path.dart';
import '../../../../core/utils/validators/app_validator.dart';
import '../../controllers/forget_password_controller.dart';
import '../widgets/left_text.dart';


class ForgetPasswordScreen extends GetView<ForgetPasswordController> {
   ForgetPasswordScreen({super.key});

  final _formKey = GlobalKey<FormState>();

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
                  child:  CustomText(
                    textAlign: TextAlign.center,
                    text: 'Forget your\nPassword?',
                    fontSize: 36.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                CustomText(
                  textAlign: TextAlign.center,
                  text: 'Enter your email to get the code',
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

                SizedBox(height: 40.h),

                /// button
                CustomButton(
                  onPressed: (){
                    print('Send Code.............................');
                    if(_formKey.currentState!.validate()){
                      controller.forgotPassword();
                    }
                  },

                  title: "Send Code",
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }
}
