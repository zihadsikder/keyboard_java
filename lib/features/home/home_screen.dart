import 'package:flutter/material.dart';
import 'package:get/get.dart';


import '../../routes/app_pages.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'home_controller.dart';

class HomeScreen extends GetView<HomeController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Custom Keyboard'),
        centerTitle: true,
      ),
      body: Obx(
        () => controller.isLoading.value
            ? Center(child: CircularProgressIndicator())
            : Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Keyboard Status',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 16),

                            Row(
                              children: [
                                Icon(
                                  controller.isKeyboardEnabled.value
                                      ? Icons.check_circle
                                      : Icons.error,
                                  color: controller.isKeyboardEnabled.value
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    controller.isKeyboardEnabled.value
                                        ? 'Your custom keyboard is enabled'
                                        : 'Your custom keyboard is not enabled',
                                    style: TextStyle(
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            if (!controller.isKeyboardEnabled.value)
                              ElevatedButton(
                                onPressed: () {
                                  controller.openInputMethodSettings();
                                },
                                child: Text('Enable Keyboard'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Customize Your Keyboard',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.palette),
                        title: Text('Themes'),
                        subtitle: Text('Customize keyboard appearance'),
                        trailing: Icon(Icons.chevron_right),
                        onTap: () => Get.toNamed(Routes.THEMES),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.settings),
                        title: Text('Settings'),
                        subtitle: Text('Configure keyboard behavior'),
                        trailing: Icon(Icons.chevron_right),
                        onTap: () => Get.toNamed(Routes.SETTINGS),
                      ),
                    ),
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.help_outline),
                        title: Text('How to Use'),
                        subtitle: Text('Learn how to use your keyboard'),
                        trailing: Icon(Icons.chevron_right),
                        onTap: () => Get.toNamed(Routes.HOW_TO_USE),
                      ),
                    ),
                  ],
                ),
              ),
      ),
      //bottomNavigationBar: BottomNavBar(currentIndex: 0),
    );
  }
}
