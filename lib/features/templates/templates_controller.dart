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

      // Ensure templates are synced with the keyboard service
      await KeyboardService.updateKeyboardTemplates(templates);
    } catch (e) {
      print('Error loading templates: $e');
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
      final success = await KeyboardService.updateKeyboardTemplates(templates);

      if (success) {
        // Set as active template
        await setActiveTemplate(newTemplate.id);

        Get.snackbar(
          'Template Saved',
          'Your template has been saved and is ready to use',
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          'Warning',
          'Template was saved but may not be available immediately. Try restarting the keyboard.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      return true;
    } catch (e) {
      print('Error saving template: $e');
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
