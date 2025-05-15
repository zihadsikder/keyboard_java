import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import '../../core/common/widgets/app_snackbar.dart';
import '../../core/services/Auth_service.dart';
import '../../core/services/network_caller.dart';
import '../../core/utils/constants/app_colors.dart';
import '../../core/utils/constants/app_urls.dart';
import '../../core/utils/logging/logger.dart';
import '../../models/template_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class TemplatesController extends GetxController {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  var templateBody = ''.obs;
  var templates = <TemplateModel>[].obs;
  var activeTemplateId = ''.obs;
  var isLoading = false.obs;
  var selectedTemplateContent = ''.obs;
  var selectedTemplate = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadTemplates();
    loadActiveTemplate();
    // Initialize the template body when text changes
    descriptionController.addListener(() {
      if (templateBody.value.isEmpty) {
        templateBody.value = descriptionController.text;
      }
    });
  }

  Future<void> loadTemplates() async {
    isLoading.value = true;
    try {
      // First, load from storage as a fallback
      templates.value = await StorageService.loadTemplates();

      // Fetch from API
      await getAllTemplate();

      // Save the updated templates to storage
      await StorageService.saveTemplates(templates);

      // Sync with keyboard service
      await KeyboardService.updateKeyboardTemplates(templates);
    } catch (e) {
      log('Error loading templates: $e');
      Get.snackbar(
        'Error',
        'Failed to load templates: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }



  Future<void> loadActiveTemplate() async {
    try {
      activeTemplateId.value = await StorageService.getActiveTemplateId();

      // Ensure active template is synced with the keyboard service
      if (activeTemplateId.value.isNotEmpty) {
        await KeyboardService.setActiveTemplate(activeTemplateId.value);
      }
    } catch (e) {
      print('Error loading active template: $e');
    }
  }

  Future<void> setActiveTemplate(String id) async {
    isLoading.value = true;
    try {
      // Update local state
      activeTemplateId.value = id;

      // Save to storage
      await StorageService.saveActiveTemplateId(id);

      // Update the keyboard service
      final success = await KeyboardService.setActiveTemplate(id);

      if (success) {
        Get.snackbar(
          'Template Activated',
          'Your selected template is now active',
          snackPosition: SnackPosition.TOP,
        );
      } else {
        Get.snackbar(
          'Warning',
          'Template was saved but may not be applied immediately. Try restarting the keyboard.',
          snackPosition: SnackPosition.TOP,
        );
      }
    } catch (e) {
      print('Error setting active template: $e');
      Get.snackbar(
        'Error',
        'Failed to set active template: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
  /// create template function
  Future<bool> saveTemplate() async {
    if (nameController.text.trim().isEmpty && descriptionController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a template name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;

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

    try {
      final Map<String, String> requestBody = {
        "name": nameController.text.trim(),
        "description": descriptionController.text.trim(),
      };

      String? token = AuthService.token;

      log("Sending template create request: $requestBody");

      final response = await NetworkCaller().postRequest(
        AppUrls.createTemplate,
        body: requestBody,
        token: 'Bearer $token',
      );

      log('Token: $token');

      if (response.isSuccess && response.responseData?['id'] != null) {
        final newTemplate = TemplateModel(
            id: response.responseData['data']['id'].toString(),
            name: nameController.text.trim(),
            description: descriptionController.text.trim(),
            userId: response.responseData['data']['userId']?.toString(),
            createdAt: DateTime.parse(response.responseData['data']['createdAt']),
        );

        templates.add(newTemplate);
        await StorageService.saveTemplates(templates);

        final success = await KeyboardService.updateKeyboardTemplates(templates);

        if (success) {
          await setActiveTemplate(newTemplate.id.toString());
          if (Get.isDialogOpen == true) {
            Get.back();
          }
          Get.snackbar(
            'Template Saved',
            'Your template has been saved and is ready to use',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Warning',
            'Template was saved but may not apply immediately. Try restarting the keyboard.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
        return true;
      } else {
        final errorMessage = response.errorMessage;
        log("Failed: $errorMessage");
        AppSnackBar.showCustomErrorSnackBar(title: 'Error!', message: errorMessage);
        return false;
      }
    } catch (e) {
      log('Exception occurred: $e');
      Get.snackbar(
        'Error',
        'Failed to save template: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      isLoading.value = false;
    }
  }

  /// template delete function
  Future<void> deleteTemplate(String id) async {
    isLoading.value = true;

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

    try {
      // Call the API to delete from server
      final response = await NetworkCaller().deleteRequest(AppUrls.deleteTemplate(id), AuthService.token);

      if (response.isSuccess) {
        // Remove from local list
        templates.removeWhere((template) => template.id == id);
        await StorageService.saveTemplates(templates);

        // If the active template was deleted, clear it
        if (activeTemplateId.value == id) {
          activeTemplateId.value = '';
          await StorageService.saveActiveTemplateId('');
          await KeyboardService.setActiveTemplate('');
        }

        // Update keyboard service
        final success = await KeyboardService.updateKeyboardTemplates(templates);

        if (success) {
          Get.snackbar(
            'Template Deleted',
            'The template has been removed',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Warning',
            'Template was deleted but changes may not apply immediately. Try restarting the keyboard.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      } else {
        AppLoggerHelper.error('Failed to delete Template from server.');
        Get.snackbar(
          'Error',
          'Failed to delete template from server',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      log('Error deleting template: $e');
      Get.snackbar(
        'Error',
        'Failed to delete template: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      isLoading.value = false;
    }
  }

  /// Get all templates from API
  Future<void> getAllTemplate() async {
    isLoading.value = true;
    String? token = AuthService.token;
    try {
      final response = await NetworkCaller().getRequest(
        AppUrls.getAllTemplate,
        token: 'Bearer $token',
      );

      if (response.isSuccess && response.responseData != null) {
        // Check if 'data' exists and is a List
        if (response.responseData['data'] is List) {
          templates.value = (response.responseData['data'] as List)
              .map((item) => TemplateModel.fromJson(item))
              .toList();
        } else {
          throw Exception('Unexpected response data format: "data" field is not a List');
        }
      } else {
        throw Exception('Failed to fetch templates: ${response.errorMessage}');
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching templates: $e');
      Get.snackbar(
        'Error',
        'Failed to fetch templates: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      if (Get.isDialogOpen == true) {
        Get.back();
      }
    }
  }





}
// /// create Template
// void createTemplate() async {
//   isLoading.value = true;
//
//   final Map<String, String> requestBody = {
//     "name":  nameController.text.trim(),
//     "text":descriptionController.text.trim(),
//   };
//
//   try {
//     // Show loading dialog
//     Get.dialog(
//       Center(
//         child: SpinKitFadingCircle(
//           color: AppColors.primary,
//           size: 50.sp,
//         ),
//       ),
//       barrierDismissible: false,
//     );
//
//     log("Sending comment create request: $requestBody");
//     String? token =  AuthService.token;
//
//     final response = await NetworkCaller().postRequest(
//         AppUrls.createTemplate, body: requestBody,
//         token: 'Bearer $token'
//
//     );
//
//     log('token:$token');
//
//     if (Get.isDialogOpen == true) {
//       Get.back();
//     }
//     if (response.isSuccess) {
//       log("Success: $response");
//
//     } else {
//       String errorMessage = response.errorMessage;
//       log("Failed: $errorMessage");
//       AppSnackBar.showCustomErrorSnackBar(title: 'Error!', message: errorMessage);
//
//     }
//   } catch (e) {
//     log("Exception occurred: $e");
//   } finally {
//     isLoading.value = false;
//     if (Get.isDialogOpen == true) {
//       Get.back();
//     }
//   }
// }

// /// Delete Profile
// Future<void> deleteTemplate(id) async {
//   isLoading.value = true;
//
//   // Show loading dialog
//   Get.dialog(
//     Center(
//       child: SpinKitFadingCircle(
//         color: AppColors.primary,
//         size: 50.sp,
//       ),
//     ),
//     barrierDismissible: false,
//   );
//
//   try {
//     final response = await NetworkCaller().deleteRequest(AppUrls.deleteTemplate(id), AuthService.token);
//
//     if (response.isSuccess) {
//       Get.snackbar('Success', 'Delete Successful');
//       if (Get.isDialogOpen == true) {
//       }
//      getAllTemplate();
//     } else {
//       AppLoggerHelper.error('Failed to delete Template.');
//       Get.snackbar('Error', 'Failed to delete Template');
//     }
//   } catch (e) {
//     AppLoggerHelper.error('Error deleting Template: $e');
//     Get.snackbar('Error', 'Error deleting Template. Please try again later.');
//   } finally {
//
//     if (Get.isDialogOpen == true) {
//       Get.back();
//     }
//     isLoading.value = false;
//   }
// }