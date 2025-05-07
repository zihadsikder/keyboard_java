// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
//
//
// import '../../models/template_model.dart';
// import '../../services/keyboard_service.dart';
// import '../../services/storage_service.dart';
//
// class TemplatesController extends GetxController {
//     final TextEditingController templateNameController = TextEditingController();
//   final TextEditingController templateTEController = TextEditingController();
//     final TextEditingController nameController = TextEditingController();
//     final TextEditingController descriptionController = TextEditingController();
//     var templateBody = ''.obs;
//   var templates = <TemplateModel>[].obs;
//   var activeTemplateId = ''.obs;
//   var isLoading = false.obs;
//     var selectedTemplateContent = ''.obs;
//     var selectedTemplate = ''.obs;
//
//     @override
//   void onInit() {
//     super.onInit();
//     loadTemplates();
//     loadActiveTemplate();
//     // Initialize the template body when text changes
//     descriptionController.addListener(() {
//       if (templateBody.value.isEmpty) {
//         templateBody.value = descriptionController.text;
//       }
//     });
//   }
//
//   Future<void> loadTemplates() async {
//     isLoading.value = true;
//     try {
//       templates.value = await StorageService.loadTemplates();
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   Future<void> loadActiveTemplate() async {
//     activeTemplateId.value = await StorageService.getActiveTemplateId();
//   }
//
//   Future<void> setActiveTemplate(String id) async {
//     activeTemplateId.value = id;
//     await StorageService.saveActiveTemplateId(id);
//     await KeyboardService.setActiveTemplate(id);
//   }
//
//     Future<bool> saveTemplate() async {
//       if (nameController.text.isEmpty) {
//         Get.snackbar(
//           'Error',
//           'Please enter a template name',
//           snackPosition: SnackPosition.BOTTOM,
//         );
//         return false;
//       }
//
//       isLoading.value = true;
//       try {
//         final newTemplate = TemplateModel(
//           id: DateTime.now().millisecondsSinceEpoch.toString(),
//           name: nameController.text,
//           description: descriptionController.text,
//           createdAt: DateTime.now(),
//         );
//
//         // Add to the list
//         templates.add(newTemplate);
//
//         // Save to storage
//         await StorageService.saveTemplates(templates);
//
//         // Update the keyboard service
//         await KeyboardService.updateKeyboardTemplates(templates);
//
//         return true;
//       } catch (e) {
//         Get.snackbar(
//           'Error',
//           'Failed to save template: $e',
//           snackPosition: SnackPosition.BOTTOM,
//         );
//         return false;
//       } finally {
//         isLoading.value = false;
//       }
//     }
//
//   Future<void> deleteTemplate(String id) async {
//     templates.removeWhere((template) => template.id == id);
//     await StorageService.saveTemplates(templates);
//
//     // If the active template was deleted, clear it
//     if (activeTemplateId.value == id) {
//       activeTemplateId.value = '';
//       await StorageService.saveActiveTemplateId('');
//       await KeyboardService.setActiveTemplate('');
//     }
//
//     // Update the keyboard service
//     await KeyboardService.updateKeyboardTemplates(templates);
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/template_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class TemplatesController extends GetxController {
  final TextEditingController templateNameController = TextEditingController();
  final TextEditingController templateTEController = TextEditingController();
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
      templates.value = await StorageService.loadTemplates();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadActiveTemplate() async {
    activeTemplateId.value = await StorageService.getActiveTemplateId();
  }

  Future<void> setActiveTemplate(String id) async {
    isLoading.value = true;
    try {
      activeTemplateId.value = id;
      await StorageService.saveActiveTemplateId(id);
      await KeyboardService.setActiveTemplate(id);

      Get.snackbar(
        'Template Activated',
        'Your selected template is now active',
        snackPosition: SnackPosition.BOTTOM,
      );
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

  Future<bool> saveTemplate() async {
    if (nameController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a template name',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;
    try {
      final newTemplate = TemplateModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: nameController.text,
        description: descriptionController.text,
        createdAt: DateTime.now(),
      );

      // Add to the list
      templates.add(newTemplate);

      // Save to storage
      await StorageService.saveTemplates(templates);

      // Update the keyboard service
      await KeyboardService.updateKeyboardTemplates(templates);

      Get.snackbar(
        'Template Saved',
        'Your template has been saved and is ready to use',
        snackPosition: SnackPosition.BOTTOM,
      );

      return true;
    } catch (e) {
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

  Future<void> deleteTemplate(String id) async {
    isLoading.value = true;
    try {
      templates.removeWhere((template) => template.id == id);
      await StorageService.saveTemplates(templates);

      // If the active template was deleted, clear it
      if (activeTemplateId.value == id) {
        activeTemplateId.value = '';
        await StorageService.saveActiveTemplateId('');
        await KeyboardService.setActiveTemplate('');
      }

      // Update the keyboard service
      await KeyboardService.updateKeyboardTemplates(templates);

      Get.snackbar(
        'Template Deleted',
        'The template has been removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print('Error deleting template: $e');
      Get.snackbar(
        'Error',
        'Failed to delete template: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
