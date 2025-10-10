import 'package:flutter/material.dart';
import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/utils/custom_utils.dart';

class DashBoardCard extends StatelessWidget {
  final String name;
  final String? pageName;
  final String image; // image path
  final Color color;

  const DashBoardCard({
    required this.name,
    required this.image,
    required this.color,
    this.pageName,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: pageName == null
          ? () => showCustomSnackBar(
              message: "This feature will be available soon.",
            )
          : () => Head.to(pageName!),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(5.0),
          border: Border.all(
            color: ColorsConst.veryPale.withValues(alpha: 0.8),
            width: 3,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: ColorsConst.textGrey2,
                  fontSize: 20,
                ),
              ),
            ),
            Image.asset(image, width: 35, height: 35, fit: BoxFit.contain),
          ],
        ),
      ),
    );
  }
}
