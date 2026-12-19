import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:keyboard_java/core/utils/constants/app_sizer.dart';
import '../../../../core/common/widgets/custom_text.dart';
import '../../../../core/utils/constants/app_colors.dart';
import '../../../../core/utils/constants/image_path.dart';



class HowToUseScreen extends StatelessWidget {
  const HowToUseScreen({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: CustomText(text: 'How to use', fontWeight: FontWeight.w700),
        centerTitle: true,
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.all(20), // Padding around the entire body
        child: ListView(
          children: [
            // Step 1
            _buildStepCard(
              stepNumber: '1',
              title: 'In order to use the text templates, tap on the "TPL" Button you will see on bottom left',
               image: ImagePath.use11,
            ),
            // Step 2
            _buildStepCard(
              stepNumber: '2',
              title: 'Enter the title and body of the text template. You can use all major text-editing tools.',
              content: 'Thank you for purchase, come again', image: ImagePath.use22,
            ),
            // Step 3
            _buildStepCard(
              stepNumber: '3',
              title: 'Use your templates in your conversations by simply tapping on them',
              content: 'Thank you for your support! \nWe truly appreciate your time and trust in us.', image: ImagePath.use33,
            ),
          ],
        ),
      ),
    );
  }

  /// Helper method to build step cards
  Widget _buildStepCard({required String stepNumber,required String image, required String title, String? content}) {
    return Container(
      margin: EdgeInsets.only(bottom: 36.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(15.h),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        spacing: 24.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50.w,

            height: 50.h,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color(0xFFFE4F2D).withOpacity(0.30),
                  offset: Offset(0, 5),
                  blurRadius: 25,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: CircleAvatar(
              backgroundColor: AppColors.secondary,
              child: CustomText(
                text: stepNumber,
                fontSize: 24.sp,
                color: AppColors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          CustomText(
            text: title,
            fontWeight: FontWeight.w500,
            fontSize: 14.sp,
            color: AppColors.textSecondary,
          ),
          //SvgPicture.asset(image),
          Image.asset(image),

        ],
      ),
    );
  }
}

