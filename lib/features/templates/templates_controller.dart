import 'package:flutter/material.dart';
import 'package:get/get.dart';



import '../../models/template_model.dart';
import '../../services/keyboard_service.dart';
import '../../services/storage_service.dart';

class TemplatesController extends GetxController {
    final TextEditingController templateNameController = TextEditingController();
  final TextEditingController templateTEController = TextEditingController();
    var templateBody = ''.obs;
  var templates = <TemplateModel>[].obs;
  var activeTemplateId = ''.obs;
  var isLoading = false.obs;
    var selectedTemplateContent = ''.obs;
    var selectedTemplate = ''.obs;
    // void selectTemplate(String template) {
    //   selectedTemplate.value = template;
    // }

    @override
  void onInit() {
    super.onInit();
    loadTemplates();
    loadActiveTemplate();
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
    activeTemplateId.value = id;
    await StorageService.saveActiveTemplateId(id);
    await KeyboardService.setActiveTemplate(id);
  }

  Future<void> deleteTemplate(String id) async {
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
  }
}
