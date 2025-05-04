import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';


import '../../core/common/widgets/custom_submit_button.dart';
import '../../core/common/widgets/custom_text.dart';
import '../../core/common/widgets/custom_textformfield.dart';
import '../../core/utils/constants/app_colors.dart';
import '../../routes/app_pages.dart';
import '../authentication/presentation/widgets/left_text.dart';
import 'create_template_controller.dart';

class CreateTemplateScreen extends GetView<CreateTemplateController> {
  const CreateTemplateScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: AppColors.backgroundLight,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: 'Lets Create Template',
                fontWeight: FontWeight.w700,
                fontSize: 32.sp,
              ),
              SizedBox(height: 16.h),

              LeftText(
                  title: 'Name',
                  color: Color(0xff8A9594)
              ),
              SizedBox(height: 6.h),
              CustomTextField(
                controller: controller.nameController,
                hintText: '',
                keyboardType: TextInputType.name,
              ),
              SizedBox(height: 32.h),
              LeftText(
                title: 'Template',
                color: Color(0xff8A9594),
              ),
              SizedBox(height: 6.h),
              TextFormField(
                maxLines: 6,
                //controller: controller.descriptionController..text = content,
                controller: controller.descriptionController,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Color(0xffE6EEEE),width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(color: Color(0xffE6EEEE),width: 1),
                  ),
                ),
              ),
              SizedBox(height: 8),
              Obx(() {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${controller.templateBody.value.length} / 1000 characters',
                    style: TextStyle(fontSize: 10.sp,fontWeight: FontWeight.w800,color: Color(0xff035551)),
                  ),
                );
              }),
              SizedBox(height: 32.h),
              CustomButton(  onPressed: () async {
                final success = await controller.saveTemplate();
                if (success) {
                  Get.offNamed(Routes.TEMPLATES);
                }
              },

                  title: 'Save'),
              SizedBox(height: 36.h),
              MaterialButton(
                height: 60.h,
                minWidth: double.infinity,
                color: AppColors.white,
                  onPressed: () => Get.back(),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                  side: BorderSide(color: Color(0xffFE4F2E),width: 1),
                ),
                child: CustomText(text: 'Cancel'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         centerTitle: true,
//         backgroundColor: AppColors.backgroundLight,
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Name',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 8),
//             TextField(
//               controller: controller.nameController,
//               decoration: InputDecoration(
//                 hintText: 'Enter template name',
//               ),
//             ),
//             SizedBox(height: 24),
//             Text(
//               'Description',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             SizedBox(height: 8),
//             TextField(
//               controller: controller.descriptionController,
//               decoration: InputDecoration(
//                 hintText: 'Enter template description',
//               ),
//               maxLines: 3,
//             ),
//             Spacer(),
//             Obx(() => ElevatedButton(
//                   onPressed: controller.isLoading.value
//                       ? null
//                       : () async {
//                           final success = await controller.saveTemplate();
//                           if (success) {
//                             Get.offNamed(Routes.TEMPLATES);
//                           }
//                         },
//                   child: Container(
//                     width: double.infinity,
//                     alignment: Alignment.center,
//                     child: controller.isLoading.value
//                         ? CircularProgressIndicator(color: Colors.white)
//                         : Text('Save'),
//                   ),
//                 )),
//             SizedBox(height: 12),
//             OutlinedButton(
//               onPressed: () => Get.back(),
//               child: Container(
//                 width: double.infinity,
//                 alignment: Alignment.center,
//                 child: Text('Cancel'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
