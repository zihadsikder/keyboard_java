// import 'package:flutter/material.dart';
//
// import '../../widgets/bottom_nav_bar.dart';
//
//
// class HowToUseScreen extends StatelessWidget {
//   const HowToUseScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('How to Use'),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildStep(
//               1,
//               'Enable the keyboard in your device settings',
//               'Go to Settings > System > Languages & input > On-screen keyboard > Manage keyboards and enable "Custom Keyboard"',
//               Icons.settings,
//             ),
//             SizedBox(height: 24),
//             _buildStep(
//               2,
//               'Select the keyboard when typing',
//               'When typing, tap the keyboard icon in the navigation bar to switch to your custom keyboard',
//               Icons.keyboard,
//             ),
//             SizedBox(height: 24),
//             _buildStep(
//               3,
//               'Customize your keyboard',
//               'Return to this app to customize themes and settings for your keyboard',
//               Icons.palette,
//             ),
//             SizedBox(height: 24),
//             Card(
//               child: Padding(
//                 padding: EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Keyboard Features',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                     SizedBox(height: 16),
//                     _buildFeature(
//                       'Shift Key',
//                       'Tap once for uppercase, double tap for caps lock',
//                       Icons.keyboard_capslock,
//                     ),
//                     _buildFeature(
//                       'Number Key',
//                       'Switch to numbers and symbols keyboard',
//                       Icons.numbers,
//                     ),
//                     _buildFeature(
//                       'Themes',
//                       'Customize keyboard appearance in the Themes section',
//                       Icons.color_lens,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//       bottomNavigationBar: BottomNavBar(currentIndex: 3),
//     );
//   }
//
//   Widget _buildStep(int number, String title, String description, IconData icon) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           width: 40,
//           height: 40,
//           decoration: BoxDecoration(
//             color: Color(0xFFFF5C39),
//             shape: BoxShape.circle,
//           ),
//           child: Center(
//             child: Text(
//               number.toString(),
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 18,
//               ),
//             ),
//           ),
//         ),
//         SizedBox(width: 16),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 8),
//               Text(
//                 description,
//                 style: TextStyle(
//                   fontSize: 14,
//                   color: Colors.grey[700],
//                 ),
//               ),
//               SizedBox(height: 16),
//               Container(
//                 height: 120,
//                 decoration: BoxDecoration(
//                   color: Colors.grey[200],
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Center(
//                   child: Icon(
//                     icon,
//                     size: 48,
//                     color: Colors.grey[400],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildFeature(String title, String description, IconData icon) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               shape: BoxShape.circle,
//             ),
//             child: Center(
//               child: Icon(
//                 icon,
//                 color: Color(0xFFFF5C39),
//               ),
//             ),
//           ),
//           SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text(
//                   description,
//                   style: TextStyle(
//                     color: Colors.grey[700],
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
