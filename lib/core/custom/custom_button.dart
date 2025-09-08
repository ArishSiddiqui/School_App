// import 'package:flutter/material.dart';
//
// import '../const/color_const.dart';
//
// class CustomButton extends StatelessWidget {
//   final String name;
//   final void Function()? onTap;
//   final bool disable;
//   const CustomButton({
//     required this.name,
//     required this.onTap,
//     this.disable = false,
//     super.key,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: 45.0,
//       width: double.infinity,
//       child: TextButton(
//         style: TextButton.styleFrom(
//           foregroundColor: ColorsConst.white,
//           backgroundColor: disable
//               ? ColorsConst.disabledGrey
//               : ColorsConst.violet,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8.0),
//           ),
//         ),
//         onPressed: onTap,
//         child: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

import '../const/color_const.dart';

enum ButtonVariant { filled, outlined }

class CustomButton extends StatelessWidget {
  final String name;
  final VoidCallback? onTap;
  final bool disable;
  final ButtonVariant variant;

  const CustomButton({
    super.key,
    required this.name,
    this.onTap,
    this.disable = false,
    this.variant = ButtonVariant.filled, // default filled
  });

  @override
  Widget build(BuildContext context) {
    final isOutlined = variant == ButtonVariant.outlined;

    return GestureDetector(
      onTap: disable ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 60.0,
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: isOutlined
              ? Colors.white
              : disable
              ? Colors.grey
              : null,
          gradient: disable || isOutlined
              ? null
              : const LinearGradient(
                  colors: [ColorsConst.violet, ColorsConst.indigo],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
          borderRadius: BorderRadius.circular(8),
          border: isOutlined
              ? Border.all(color: Colors.deepPurple, width: 1.2)
              : null,
        ),
        child: Center(
          child: Text(
            name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isOutlined
                  ? Colors.black
                  : Colors.white, // black for outlined, white for filled
            ),
          ),
        ),
      ),
    );
  }
}
