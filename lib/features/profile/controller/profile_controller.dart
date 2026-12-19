import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/profile/model/profile_model.dart';

import '../../../core/common/widgets/app_snackbar.dart';
import '../../../core/services/Auth_service.dart';
import '../../../core/services/network_caller.dart';
import '../../../core/utils/constants/app_colors.dart';
import '../../../core/utils/constants/app_urls.dart';
import '../../../core/utils/logging/logger.dart';

class ProfileController extends GetxController {
  final TextEditingController nameTEController = TextEditingController();
  final TextEditingController emailTEController = TextEditingController();
  final TextEditingController phoneTEController = TextEditingController();
  final TextEditingController genderTEController = TextEditingController();
  final TextEditingController dobTEController = TextEditingController();
  final profileData = GetMyProfile().obs;
  final inProgress = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfileData();
  }

  String? token = AuthService.token;

  /// get profile data
  Future<void> fetchProfileData() async {
    inProgress.value = true;
    try {
      final response = await NetworkCaller().getRequest(
        AppUrls.getProfile,
        token: "Bearer $token",
      );
      log("Auth Token: $token");

      if (response.isSuccess && response.responseData != null) {
        profileData.value = GetMyProfile.fromJson(response.responseData);
      } else {
        AppLoggerHelper.error('Failed to fetch profile data.');
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching profile data: $e');
    } finally {
      inProgress.value = false;
    }
  }

  /// profile edit
  Future<void> profileUpdate() async {
    try {
      // Show loading dialog
      Get.dialog(
        Center(
          child: SpinKitFadingCircle(
            color: AppColors.primary,
            size: 50.sp,
          ),
        ),
        barrierDismissible: false,
      );
      final Map<String, dynamic> requestBody = {
        "name":
            nameTEController.text.trim().isNotEmpty
                ? nameTEController.text.trim()
                : profileData.value.data?.name ?? '',
        "phone":
            phoneTEController.text.trim().isNotEmpty
                ? phoneTEController.text.trim()
                : profileData.value.data?.phone ?? '',
        "gender":
            genderTEController.text.trim().isNotEmpty
                ? genderTEController.text.trim()
                : profileData.value.data?.gender ?? '',
        "dateOfBirth":
            dobTEController.text.trim().isNotEmpty
                ? dobTEController.text.trim()
                : profileData.value.data?.dateOfBirth ?? '',
      };

      String? token = AuthService.token;
      final response = await NetworkCaller().putRequest(
        AppUrls.updateProfile,
        body: requestBody,
        token: 'Bearer $token',
      );
      log('token bearer: $token');

      if (response.isSuccess) {
        log('Response is Success');
        Get.back();
        AppSnackBar.showSuccess("Profile Data Has been Updated");
        fetchProfileData();
        nameTEController.clear();
        phoneTEController.clear();
        genderTEController.clear();
        dobTEController.clear();
      } else {
        AppSnackBar.showError('Failed profile update. Please try again.');
      }
    } catch (e) {
      AppLoggerHelper.error('Error: $e');
      AppSnackBar.showError('Something went wrong');
    } finally {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
    }
  }
}
