import 'package:flutter/material.dart';
import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/color_const.dart';

class DashBoardCard extends StatelessWidget {
  final String name;
  final String? pageName;
  final IconData icon;
  const DashBoardCard({
    required this.name,
    required this.icon,
    this.pageName,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: pageName == null ? null : () => Head.to(pageName!),
      child: Container(
        decoration: BoxDecoration(
          color: ColorsConst.bgGrey,
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: ColorsConst.primary),
            const SizedBox(height: 8.0),
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: ColorsConst.textGrey2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
