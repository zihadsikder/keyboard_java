import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';


import '../../../../core/common/widgets/custom_submit_button.dart';

import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/common/widgets/custom_textformfield.dart';
import '../../../../core/services/Auth_service.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/icon_path.dart';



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
        actions: [IconButton(onPressed: (){
          _showContactOptions(context);
        }, icon: Icon(Icons.logout, color: Colors.red,))],
      ),
      body: Obx(
          (){
            final profile = controller.profileData.value.data;
            if (controller.inProgress.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (profile == null) {
              return const Center(child: Text('An Unexpected Server Error!'));
            }
           return SafeArea(

              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 48.h),
                      CustomText(
                        textAlign: TextAlign.center,
                        text: controller.profileData.value.data?.name ?? 'N/A',
                        fontSize: 28.sp,

                      ),
                      CustomText(
                        textAlign: TextAlign.center,
                        text: controller.profileData.value.data?.email ?? 'N/A',
                        fontSize: 15.sp,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w400,
                      ),

                      InkWell(
                        onTap: () {
                          //controller;
                        },
                        child: GestureDetector(
                          onTap: controller.profileUpdate,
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
                      ),
                      LeftText(title: 'Name'),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        controller: controller.nameTEController..text = controller.profileData.value.data?.name ?? 'N/A',

                        hintText: '',
                        keyboardType: TextInputType.name,
                        prefixIcon: Image.asset(IconPath.person),

                      ),
                      SizedBox(height: 16.h),
                      LeftText(title: 'Email'),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        readOnly: true,
                        controller: controller.emailTEController..text = controller.profileData.value.data?.email ?? 'N/A',

                        hintText: '',
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Image.asset(IconPath.email),

                      ),

                      SizedBox(height: 16.h),
                      LeftText(title: 'Phone'),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        controller: controller.phoneTEController..text = controller.profileData.value.data?.phone ?? 'N/A',

                        hintText: '',
                        keyboardType: TextInputType.phone,
                        prefixIcon: Image.asset(IconPath.call),

                      ),
                      SizedBox(height: 16.h),
                      LeftText(title: 'Gender'),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        readOnly: true,
                        controller: controller.genderTEController..text = controller.profileData.value.data?.gender ?? 'N/A',
                        hintText: '',
                        keyboardType: TextInputType.text,
                        prefixIcon: Image.asset(IconPath.gender),

                      ),
                      SizedBox(height: 16.h),
                      LeftText(title: 'Date of Birth'),
                      SizedBox(height: 6.h),
                      CustomTextField(
                        readOnly: true,
                        controller: controller.dobTEController
                          ..text = controller.profileData.value.data?.dateOfBirth ?? 'N/A',
                              // Format date to `dd MMM yyyy` (e.g., 12 Oct 2025)
                        hintText: '',
                        keyboardType: TextInputType.datetime,
                        prefixIcon: Image.asset(IconPath.calendar),
                      ),

                      SizedBox(height: 16.h),

                    ],
                  ),
                ),
              ),
            );
          }
      ),
    );
  }
}

void _showContactOptions(BuildContext context) {
  showModalBottomSheet(
    backgroundColor: AppColors.white,
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (BuildContext context) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              text: 'Logout',
              fontSize: 20.sp,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: 16.h),
            const Divider(
              thickness: 1,
              color: AppColors.textPrimary,
            ),
            SizedBox(height: 16.h),
            const CustomText(
              text: 'Are you sure you want to log out?',
              color: AppColors.textPrimary,
            ),
            SizedBox(height: 24.h),
            Row(
              children: [
                Expanded(
                    child: CustomButton(
                      onPressed: () {
                        Get.back();
                      },
                      title: 'Cancel',
                      radius: 36.h,
                    )),
                SizedBox(
                  width: 16.w,
                ),
                Expanded(
                    child: CustomButton(
                      onPressed: () async {
                        await AuthService.logoutUser();
                      },
                      title: 'Yes, Logout',

                      radius: 36.h,

                    )),
              ],
            ),
            SizedBox(height: 24.h),
          ],
        ),
      );
    },
  );
}
