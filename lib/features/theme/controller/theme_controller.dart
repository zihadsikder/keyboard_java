// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import '../../../core/common/widgets/app_snackbar.dart';
//
// class ThemeController extends GetxController{
//
//
//   final profileImage = Rxn<XFile>();
//   RxString imagePath = ''.obs;
//
//   ///Method to pick image from gallery
//   Future<void> pickImageFromGallery() async {
//     final ImagePicker picker = ImagePicker();
//     try {
//       final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//       if (image != null) {
//         profileImage.value = image;
//         imagePath.value = image.path;
//       } else {
//         AppSnackBar.showCustomErrorSnackBar(
//           title: 'Error',
//           message: 'No image selected.',
//         );
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to pick image');
//     }
//   }
//   ///Method to pick image from gallery
//   Future<void> pickImageFromCamera() async {
//     final ImagePicker picker = ImagePicker();
//     try {
//       final XFile? image = await picker.pickImage(source: ImageSource.camera);
//       if (image != null) {
//         profileImage.value = image;
//         imagePath.value = image.path;
//       } else {
//         AppSnackBar.showCustomErrorSnackBar(
//           title: 'Error',
//           message: 'No image selected.',
//         );
//       }
//     } catch (e) {
//       Get.snackbar('Error', 'Failed to pick image');
//     }
//   }
//
// }