import 'dart:convert';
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
  void onInit()  {
    super.onInit();
    //await StorageService.initialize(); // Initialize Hive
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
      // Check keyboard status on iOS
      if (GetPlatform.isIOS && !await KeyboardService.isKeyboardEnabled()) {
        Get.snackbar(
          'Enable Keyboard',
          'Please enable the keyboard in Settings > General > Keyboard > Keyboards > Add New Keyboard.',
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 5),
          mainButton: TextButton(
            onPressed: () => KeyboardService.openKeyboardSettings(),
            child: Text('Open Settings'),
          ),
        );
      }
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

    } finally {
      isLoading.value = false;
    }
  }

  /// Create template function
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
          color: AppColors.secondary,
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
      log('Full response: ${jsonEncode(response.responseData)}'); // Log the full response for debugging

      if (response.isSuccess) {
        // Check if responseData contains the expected structure
        if (response.responseData != null && response.responseData['data'] != null && response.responseData['data']['id'] != null) {
          final newTemplate = TemplateModel(
            id: response.responseData['data']['id'].toString(),
            name: nameController.text.trim(),
            description: descriptionController.text.trim(),
            userId: response.responseData['data']['userId']?.toString(),
            createdAt: DateTime.parse(response.responseData['data']['created_at'] ?? DateTime.now().toIso8601String()), // Use created_at and provide fallback
          );

          templates.add(newTemplate);
          await StorageService.saveTemplates(templates);

          final success = await KeyboardService.updateKeyboardTemplates(templates);

          // Close the loading dialog immediately on success
          if (Get.isDialogOpen == true) {
            Get.back();
          }

          if (success) {
            await setActiveTemplate(newTemplate.id.toString());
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
          // Handle case where id is missing even though isSuccess is true
          final errorMessage = 'Unexpected response: ID is missing in success response';
          log("Failed: $errorMessage");

          // Delay closing the dialog by 2 seconds
          await Future.delayed(Duration(seconds: 2));
          if (Get.isDialogOpen == true) {
            Get.back();
          }

          AppSnackBar.showCustomErrorSnackBar(title: 'Error!', message: errorMessage);
          return false;
        }
      } else {
        final errorMessage = response.errorMessage ?? 'Unknown error occurred';
        log("Failed: $errorMessage");

        // Delay closing the dialog by 2 seconds on error
        await Future.delayed(Duration(seconds: 2));
        if (Get.isDialogOpen == true) {
          Get.back();
        }

        AppSnackBar.showCustomErrorSnackBar(title: 'Error!', message: errorMessage);
        return false;
      }
    } catch (e) {
      log('Exception occurred: $e');

      // Delay closing the dialog by 2 seconds on exception
      await Future.delayed(Duration(seconds: 2));
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      Get.snackbar(
        'Error',
        'Failed to save template: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }


  /// Template delete function
  Future<void> deleteTemplate(String id) async {
    isLoading.value = true;

    // Show loading dialog
    Get.dialog(
      Center(
        child: SpinKitFadingCircle(
          color: AppColors.secondary,
          size: 50.sp,
        ),
      ),
      barrierDismissible: false,
    );

    String? token = AuthService.token;

    try {
      // Call the API to delete from server
      final response = await NetworkCaller().deleteRequest(AppUrls.deleteTemplate(id), 'Bearer $token');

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

        // Close the loading dialog immediately on success
        if (Get.isDialogOpen == true) {
          Get.back();
        }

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

        // Delay closing the dialog by 2 seconds on error
        await Future.delayed(Duration(seconds: 2));
        if (Get.isDialogOpen == true) {
          Get.back();
        }

        Get.snackbar(
          'Error',
          'Failed to delete template from server',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      log('Error deleting template: $e');

      // Delay closing the dialog by 2 seconds on exception
      await Future.delayed(Duration(seconds: 2));
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      Get.snackbar(
        'Error',
        'Failed to delete template: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Get all templates from API
  // Future<void> getAllTemplate() async {
  //   isLoading.value = true;
  //   String? token = AuthService.token;
  //   try {
  //     final response = await NetworkCaller().getRequest(
  //       AppUrls.getAllTemplate,
  //       token: 'Bearer $token',
  //     );
  //
  //     if (response.isSuccess && response.responseData != null) {
  //       // Check if 'data' exists and is a List
  //       if (response.responseData['data'] is List) {
  //         templates.value = (response.responseData['data'] as List)
  //             .map((item) => TemplateModel.fromJson(item))
  //             .toList();
  //       } else {
  //         throw Exception('Unexpected response data format: "data" field is not a List');
  //       }
  //     } else {
  //       throw Exception('Failed to fetch templates: ${response.errorMessage}');
  //     }
  //   } catch (e) {
  //     AppLoggerHelper.error('Error fetching templates: $e');
  //     Get.snackbar(
  //       'Error',
  //       'Failed to fetch templates: $e',
  //       snackPosition: SnackPosition.BOTTOM,
  //     );
  //   } finally {
  //     isLoading.value = false;
  //     if (Get.isDialogOpen == true) {
  //       Get.back();
  //     }
  //   }
  // }
  Future<void> getAllTemplate() async {
    isLoading.value = true;
    String? token = AuthService.token;
    try {
      final response = await NetworkCaller().getRequest(
        AppUrls.getAllTemplate,
        token: 'Bearer $token',
      );

      if (response.isSuccess && response.responseData != null) {
        if (response.responseData['data'] is List) {
          templates.value = (response.responseData['data'] as List)
              .map((item) => TemplateModel.fromJson(item))
              .toList();
        } else {
          print('Unexpected response format: ${response.responseData}');
          templates.value = [];
        }
      } else {
        throw Exception('Failed to fetch templates: ${response.errorMessage ?? 'Unknown error'}');
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching templates on ${GetPlatform.isIOS ? 'iOS' : 'Android'}: $e');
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
