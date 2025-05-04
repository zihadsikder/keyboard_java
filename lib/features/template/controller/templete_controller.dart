// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// class TemplateController extends GetxController {
//
//   final TextEditingController templateNameController = TextEditingController();
//   final TextEditingController templateTEController = TextEditingController();
//
//
//   var selectedTemplateId = ''.obs;
//   var selectedTemplateContent = ''.obs;
//
//   final List<String> templatesList = [
//     "I will be late, see you at the...",
//     "Love you too, take care...",
//     "I'm sorry, you are right...",
//     'Thanks alot...',
//     "That's what I was trying to say...",
//     'You were right all along...',
//     'That was a genuine LOL moment...'
//   ];
//
//   var selectedTemplate = ''.obs;
//   var templateName = ''.obs;
//   var templateBody = ''.obs;
//
//   // Select template to edit
//   void selectTemplate(String template) {
//     selectedTemplate.value = template;
//   }
//
//
//   // Update template body
//   void updateTemplateBody(String body) {
//     templateBody.value = body;
//   }
//
//
//   RxInt selectedIndex = (-1).obs;
//   void toggleSelectionTemplates(int index) {
//     selectedIndex.value = index;
//   }
// }
//
