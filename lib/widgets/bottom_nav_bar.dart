// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../routes/app_pages.dart';
//
//
// class BottomNavBar extends StatelessWidget {
//   final int currentIndex;
//
//   const BottomNavBar({super.key, required this.currentIndex});
//
//   @override
//   Widget build(BuildContext context) {
//     return BottomNavigationBar(
//       currentIndex: currentIndex,
//       type: BottomNavigationBarType.fixed,
//       selectedItemColor: Color(0xFFFF5C39),
//       unselectedItemColor: Colors.grey,
//       items: [
//         BottomNavigationBarItem(
//           icon: Icon(Icons.home),
//           label: 'Home',
//         ),
//         BottomNavigationBarItem(
//           icon: Icon(Icons.palette),
//           label: 'Themes',
//         ),
//         BottomNavigationBarItem(
//           icon: Icon(Icons.settings),
//           label: 'Settings',
//         ),
//         BottomNavigationBarItem(
//           icon: Icon(Icons.help_outline),
//           label: 'Help',
//         ),
//       ],
//       onTap: (index) {
//         switch (index) {
//           case 0:
//             Get.offNamed(Routes.HOME);
//             break;
//           case 1:
//             Get.offNamed(Routes.THEMES);
//             break;
//           case 2:
//             Get.offNamed(Routes.SETTINGS);
//             break;
//           case 3:
//             Get.offNamed(Routes.HOW_TO_USE);
//             break;
//         }
//       },
//     );
//   }
// }
