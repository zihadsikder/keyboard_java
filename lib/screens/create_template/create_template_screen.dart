import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../routes/app_pages.dart';
import 'create_template_controller.dart';

class CreateTemplateScreen extends GetView<CreateTemplateController> {
  const CreateTemplateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Let\'s Create Template'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Name',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: controller.nameController,
              decoration: InputDecoration(
                hintText: 'Enter template name',
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Description',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: controller.descriptionController,
              decoration: InputDecoration(
                hintText: 'Enter template description',
              ),
              maxLines: 3,
            ),
            Spacer(),
            Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () async {
                          final success = await controller.saveTemplate();
                          if (success) {
                            Get.offNamed(Routes.TEMPLATES);
                          }
                        },
                  child: Container(
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: controller.isLoading.value
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text('Save'),
                  ),
                )),
            SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Get.back(),
              child: Container(
                width: double.infinity,
                alignment: Alignment.center,
                child: Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
