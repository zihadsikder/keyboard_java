import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/screens/themes/themes_controller.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/keyboard_preview.dart';

class ThemesScreen extends GetView<ThemesController> {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Keyboard Themes'),
        centerTitle: true,
      ),
      body: Obx(
            () => controller.isLoading.value
            ? Center(child: CircularProgressIndicator())
            : ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: controller.themes.length,
              itemBuilder: (context, index) {
                final theme = controller.themes[index];

                return Obx(() {
                  final isSelected = theme.id == controller.activeThemeId.value;

                  return GestureDetector(
                    onTap: () => controller.setActiveTheme(theme.id),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? Color(0xFFFF5C39) : Colors.transparent,
                          width: 2,
                        ),
                        color: isSelected ? theme.backgroundColor.withOpacity(0.05) : Colors.transparent, // subtle highlight
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8),
                            child: Row(
                              children: [
                                Text(
                                  theme.name,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Spacer(),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: Color(0xFFFF5C39),
                                  ),
                              ],
                            ),
                          ),
                          KeyboardPreview(theme: theme),
                        ],
                      ),
                    ),
                  );
                });
              },
        ),
      ),
      //bottomNavigationBar: BottomNavBar(currentIndex: 1),
    );
  }
}