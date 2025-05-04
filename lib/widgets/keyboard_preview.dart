// import 'package:flutter/material.dart';
// import '../models/theme_model.dart';
//
// class KeyboardPreview extends StatelessWidget {
//   final KeyboardThemeModel theme;
//
//   const KeyboardPreview({
//     super.key,
//     required this.theme,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 200,
//       decoration: BoxDecoration(
//         color: theme.backgroundColor,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           _buildKeyboardRow(['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']),
//           _buildKeyboardRow(['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L']),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               _buildSpecialKey('⇧'),
//               // Fix: Use individual widgets instead of spreading
//               ..._buildKeyList(['Z', 'X', 'C', 'V', 'B', 'N', 'M']),
//               _buildSpecialKey('⌫'),
//             ],
//           ),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               _buildSpecialKey('123'),
//               _buildSpaceKey(),
//               _buildSpecialKey('↵'),
//             ],
//           ),
//           SizedBox(height: 8),
//         ],
//       ),
//     );
//   }
//
//   // This method returns a Row widget (not an Iterable)
//   Widget _buildKeyboardRow(List<String> keys) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: keys.map((key) => _buildKey(key)).toList(),
//     );
//   }
//
//   // New method that returns a List of widgets (an Iterable)
//   List<Widget> _buildKeyList(List<String> keys) {
//     return keys.map((key) => _buildKey(key)).toList();
//   }
//
//   Widget _buildKey(String label) {
//     return Container(
//       margin: EdgeInsets.all(2),
//       width: 24,
//       height: 32,
//       decoration: BoxDecoration(
//         color: theme.keyColor,
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: Center(
//         child: Text(
//           label,
//           style: TextStyle(
//             color: theme.textColor,
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSpecialKey(String label) {
//     return Container(
//       margin: EdgeInsets.all(2),
//       width: 40,
//       height: 32,
//       decoration: BoxDecoration(
//         color: theme.specialKeyColor,
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: Center(
//         child: Text(
//           label,
//           style: TextStyle(
//             color: theme.specialKeyTextColor,
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSpaceKey() {
//     return Container(
//       margin: EdgeInsets.all(2),
//       width: 120,
//       height: 32,
//       decoration: BoxDecoration(
//         color: theme.specialKeyColor,
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: Center(
//         child: Text(
//           'space',
//           style: TextStyle(
//             color: theme.specialKeyTextColor,
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../features/themes/themes_controller.dart';
import '../models/theme_model.dart';


class KeyboardPreview extends GetView<ThemesController> {
  final KeyboardThemeModel theme;

  const KeyboardPreview({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isActive = theme.id == controller.activeThemeId.value;

      return AnimatedContainer(
        duration: Duration(milliseconds: 200),
        height: 200,
        decoration: BoxDecoration(
          color: theme.backgroundColor,
          borderRadius: BorderRadius.circular(8),

          boxShadow: isActive
              ? [
            BoxShadow(
              color: Color(0x33FF5C39),
              blurRadius: 10,
              offset: Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildKeyboardRow(['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']),
            _buildKeyboardRow(['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L']),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSpecialKey('⇧'),
                ..._buildKeyList(['Z', 'X', 'C', 'V', 'B', 'N', 'M']),
                _buildSpecialKey('⌫'),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSpecialKey('123'),
                _buildSpaceKey(),
                _buildSpecialKey('↵'),
              ],
            ),
            SizedBox(height: 8),
          ],
        ),
      );
    });
  }

  Widget _buildKeyboardRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: keys.map((key) => _buildKey(key)).toList(),
    );
  }

  List<Widget> _buildKeyList(List<String> keys) {
    return keys.map((key) => _buildKey(key)).toList();
  }

  Widget _buildKey(String label) {
    return Container(
      margin: EdgeInsets.all(2),
      width: 24,
      height: 32,
      decoration: BoxDecoration(
        color: theme.keyColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: theme.textColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialKey(String label) {
    return Container(
      margin: EdgeInsets.all(2),
      width: 40,
      height: 32,
      decoration: BoxDecoration(
        color: theme.specialKeyColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: theme.specialKeyTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSpaceKey() {
    return Container(
      margin: EdgeInsets.all(2),
      width: 120,
      height: 32,
      decoration: BoxDecoration(
        color: theme.specialKeyColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          'space',
          style: TextStyle(
            color: theme.specialKeyTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
