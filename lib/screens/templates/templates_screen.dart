import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/screens/create_template/create_template_screen.dart';
import 'package:keyboard_java/screens/create_theme/create_theme_screen.dart';

import 'package:keyboard_java/screens/templates/templates_controller.dart';

import '../../routes/app_pages.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/template_list_item.dart';

class TemplatesScreen extends GetView<TemplatesController> {
  const TemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Templates'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            color: Color(0xFFFF5C39),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Premium Templates',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Icon(
                  Icons.star,
                  color: Colors.white,
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(
              () => controller.isLoading.value
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: EdgeInsets.all(16),
                      itemCount: controller.templates.length,
                      itemBuilder: (context, index) {
                        final template = controller.templates[index];
                        return TemplateListItem(
                          template: template,
                          onTap: () {
                            // Handle template selection
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      //bottomNavigationBar: BottomNavBar(currentIndex: 0),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.toNamed(Routes.CREATE_TEMPLATE),
        backgroundColor: Color(0xFFFF5C39),
        child: Icon(Icons.add),
      ),
    );
  }
}
