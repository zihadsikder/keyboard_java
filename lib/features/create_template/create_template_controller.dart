import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../models/template_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';


class CreateTemplateController extends GetxController {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  var templateBody = ''.obs;
  var isLoading = false.obs;
  var templates = <TemplateModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadTemplates();
  }

  @override
  void onClose() {
    nameController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  Future<void> loadTemplates() async {
    templates.value = await StorageService.loadTemplates();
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
}
