import 'package:flutter/material.dart';

import '../../../../../core/const/color_const.dart';

class PlanTile extends StatelessWidget {
  final String name;
  final double plannedSqft;
  final double preRecceSqft;
  final void Function()? onIconButtonTap;
  final void Function()? onTileTap;
  const PlanTile({
    required this.name,
    required this.plannedSqft,
    required this.preRecceSqft,
    this.onIconButtonTap,
    this.onTileTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTileTap,
      child: Container(
        color: ColorsConst.bgGrey,
        padding: const EdgeInsets.all(16.0),
        child: Row(
          spacing: 16.0,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4.0,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16.0,
                      color: ColorsConst.textDarkBlack,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Planned SqFt: ',
                          style: TextStyle(
                            color: ColorsConst.textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: "$plannedSqft sqft",
                          style: const TextStyle(
                            color: ColorsConst.textGrey2, // different color
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  RichText(
                    text: TextSpan(
                      children: [
                        const TextSpan(
                          text: 'Pre Recce SqFt: ',
                          style: TextStyle(
                            color: ColorsConst.textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: "$preRecceSqft sqft",
                          style: const TextStyle(
                            color: ColorsConst.textGrey2, // different color
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              style: IconButton.styleFrom(
                backgroundColor: ColorsConst.primary.withValues(alpha: 0.125),
                minimumSize: const Size(50.0, 50.0),
              ),
              onPressed: onIconButtonTap,
              tooltip: "Consent Form",
              icon: const Icon(
                Icons.assignment_outlined,
                color: ColorsConst.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
