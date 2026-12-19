import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import 'package:keyboard_java/features/templates/templates_controller.dart';
import '../models/template_model.dart';

class TemplateListItem extends StatelessWidget {
  final TemplateModel template;
  final VoidCallback onTap;

  TemplateListItem({
    super.key,
    required this.template,
    required this.onTap,
  });

  final TemplatesController controller = Get.find<TemplatesController>();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap();
        // Set this template as active when tapped
        controller.setActiveTemplate(template.id.toString());
      },
      child: Obx(() {
        final isSelected = controller.activeTemplateId.value == template.id;

        return Container(
          margin: EdgeInsets.symmetric(vertical: 4),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFFF3F0) : Colors.white,
            borderRadius: BorderRadius.circular(50.h),
            border: Border.all(
              color: isSelected ? const Color(0xFFFF5C39) : const Color(0xFFE6EEEE),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  template.name ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? const Color(0xFF262626) : const Color(0xFF8A9594),
                  ),
                ),
              ),
              Icon(
                isSelected ? Icons.check_circle : Icons.menu,
                color: isSelected ? const Color(0xFFFF5C39) : const Color(0xFFB0B7B7),
                size: 20,
              ),
            ],
          ),
        );
      }),
    );
  }
}
