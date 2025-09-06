import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/const/asset_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';

class PlanTile extends StatelessWidget {
  final Map<String, dynamic> plan;
  final void Function()? onButtonTap;
  final void Function()? onTileTap;
  PlanTile({required this.plan, this.onButtonTap, this.onTileTap, super.key});

  final ValueNotifier<bool> expandNotifier = ValueNotifier<bool>(false);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTileTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: ColorsConst.black.withValues(alpha: 0.18),
              offset: const Offset(0, 20.0),
              blurRadius: 15.0,
            ),
          ],
          borderRadius: BorderRadius.circular(20.0),
          gradient: const LinearGradient(
            colors: [ColorsConst.white, ColorsConst.lightYellow],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: ValueListenableBuilder(
          valueListenable: expandNotifier,
          builder: (context, isExpanded, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${plan["projectName"]}',
                        style: const TextStyle(
                          fontSize: 16.0,
                          color: ColorsConst.iconBlack,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SvgPicture.asset(AssetIcons.project, height: 22.0),
                  ],
                ),
                const SizedBox(height: 16.0),
                const Text(
                  'Tehsil',
                  style: TextStyle(
                    color: ColorsConst.iconBlack,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  "${plan["villageName"]}",
                  style: const TextStyle(
                    fontSize: 20.0,
                    color: ColorsConst.violet,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12.0),
                const Text(
                  'School',
                  style: TextStyle(
                    color: ColorsConst.iconBlack,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4.0),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "${plan["schoolName"]}",
                        style: const TextStyle(
                          fontSize: 20.0,
                          color: ColorsConst.violet,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SvgPicture.asset(AssetIcons.school, width: 22.0),
                  ],
                ),
                const SizedBox(height: 16.0),
                Row(
                  spacing: 8.0,
                  children: [
                    _SqFtCard(
                      title: "Planned Sq. Ft:",
                      value: '${plan["plannedSqft"]}',
                    ),
                    _SqFtCard(
                      title: "Completed Sq. Ft:",
                      value: '${plan["preRecceSqft"]}',
                    ),
                  ],
                ),
                if (isExpanded) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: CustomButton(
                      name: "Consent Form",
                      onTap: onButtonTap,
                    ),
                  ),
                ],
                InkWell(
                  onTap: () => expandNotifier.value = !isExpanded,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 250),
                        child: SvgPicture.asset(
                          AssetIcons.arrowDownUp,
                          width: 22.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SqFtCard extends StatelessWidget {
  final String title;
  final String value;
  const _SqFtCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20.0),
          color: ColorsConst.yellow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12.0,
                color: ColorsConst.iconBlack,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              value,
              style: const TextStyle(
                fontSize: 16.0,
                color: ColorsConst.violet,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
