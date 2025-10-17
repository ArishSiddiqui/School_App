import 'package:can_image/core/const/app_const.dart';
// import 'package:dotted_border/dotted_border.dart';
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
    CustomLogger.pP(plan);
    // final double latitude = 19.444167;
    // final double longitude = 72.899167;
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
          gradient: lightYellowGradient,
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
                        '${plan["villageName"]}',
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
                // const Text(
                //   'Tehsil',
                //   style: TextStyle(
                //     color: ColorsConst.iconBlack,
                //     fontWeight: FontWeight.bold,
                //   ),
                // ),
                // const SizedBox(height: 4.0),
                // Text(
                //   "${plan["villageName"]}",
                //   style: const TextStyle(
                //     fontSize: 20.0,
                //     color: ColorsConst.violet,
                //     fontWeight: FontWeight.bold,
                //   ),
                // ),
                // const SizedBox(height: 12.0),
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
                if (isExpanded) ...[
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
                        value: '${plan["calculatedSqft"] ?? 0.0}',
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: (plan["consentFormSubmited"] ?? false)
                        ? CustomButton(name: "Consent Form", onTap: onButtonTap)
                        : const Center(
                            child: Text("Consent Form Has Been Submitted"),
                          ),
                  ),
                  // QuestionText(
                  //   text: "VRI Photos",
                  // ),
                  // const SizedBox(height: 16.0),
                  // GridView.builder(
                  //   shrinkWrap: true,
                  //   physics: const NeverScrollableScrollPhysics(),
                  //   itemCount: 1,
                  //   gridDelegate:
                  //   const SliverGridDelegateWithFixedCrossAxisCount(
                  //     crossAxisCount: 3,
                  //     crossAxisSpacing: 4.0,
                  //     mainAxisSpacing: 4.0,
                  //   ),
                  //   itemBuilder: (context, index) =>
                  //   // index == state.wallImages.length
                  //   //     ?
                  //   GestureDetector(
                  //     // onTap: () => notifier.pickWallImage(
                  //     //   wallID: wallID,
                  //     //   isMonitoringRequired: isMonitoringRequired,
                  //     //   folderAppendedPath: folderAppendedPath,
                  //     // ),
                  //     child: DottedBorder(
                  //       radius: const Radius.circular(8.0),
                  //       borderType: BorderType.RRect,
                  //       strokeWidth: 0.5,
                  //       color: ColorsConst.purple,
                  //       dashPattern: const [8, 2],
                  //       child: Container(
                  //         alignment: Alignment.center,
                  //         decoration: BoxDecoration(
                  //           borderRadius: BorderRadius.circular(8.0),
                  //           color: ColorsConst.lightPurple,
                  //         ),
                  //         child: Column(
                  //           mainAxisAlignment: MainAxisAlignment.center,
                  //           crossAxisAlignment:
                  //           CrossAxisAlignment.center,
                  //           children: [
                  //             SvgPicture.asset(
                  //               AssetIcons.vri, // 'assets/icons/Vri.svg'
                  //               color: ColorsConst.violet.withOpacity(0.5), // same effect as alpha
                  //               width: 24, // optional, set desired width
                  //               height: 24, // optional, set desired height
                  //             ),
                  //
                  //             // Text(
                  //             //   "Add Photo",
                  //             //   style: TextStyle(
                  //             //     color: ColorsConst.violet.withValues(
                  //             //       alpha: 0.5,
                  //             //     ),
                  //             //     fontWeight: FontWeight.w600,
                  //             //   ),
                  //             // ),
                  //           ],
                  //         ),
                  //       ),
                  //     ),
                  //   )
                  //   //     : GestureDetector(
                  //   //   // onTap: () => notifier.goToImageViewerPage(
                  //   //   //   state.wallImages[index]["imagePath"],
                  //   //   // ),
                  //   //   child: Container(
                  //   //     decoration: BoxDecoration(
                  //   //       borderRadius: BorderRadius.circular(8.0),
                  //   //       border: Border.all(
                  //   //         color: ColorsConst.violet.withValues(
                  //   //           alpha: 0.15,
                  //   //         ),
                  //   //       ),
                  //   //       image: DecorationImage(
                  //   //         image: FileImage(
                  //   //           File(
                  //   //             state.wallImages[index]["imagePath"],
                  //   //           ),
                  //   //         ),
                  //   //         fit: BoxFit.cover,
                  //   //       ),
                  //   //     ),
                  //   //     child: isSynced
                  //   //         ? null
                  //   //         : Stack(
                  //   //       children: [
                  //   //         Positioned(
                  //   //           right: 0.0,
                  //   //           child: IconButton(
                  //   //             style: IconButton.styleFrom(
                  //   //               backgroundColor: ColorsConst
                  //   //                   .black
                  //   //                   .withValues(alpha: 0.4),
                  //   //             ),
                  //   //             onPressed: () =>
                  //   //                 notifier.deleteWallImage(
                  //   //                   id: wallID,
                  //   //                   index: index,
                  //   //                   isMonitoringRequired:
                  //   //                   isMonitoringRequired,
                  //   //                 ),
                  //   //             icon: const Icon(
                  //   //               Icons.delete_outline_rounded,
                  //   //               color: ColorsConst.white,
                  //   //             ),
                  //   //           ),
                  //   //         ),
                  //   //       ],
                  //   //     ),
                  //   //   ),
                  //   // ),
                  // ),
                  // Row(
                  //   spacing: 12.0,
                  //   children: [
                  //     SvgPicture.asset(AssetIcons.location),
                  //     Expanded(
                  //       child: Text(
                  //         "$latitude, $longitude",
                  //         style: const TextStyle(
                  //           fontSize: 13.0,
                  //           fontWeight: FontWeight.w500,
                  //           color: ColorsConst.iconBlack,
                  //         ),
                  //       ),
                  //     ),
                  //     TextButton(
                  //       style: TextButton.styleFrom(
                  //         backgroundColor: ColorsConst.lightPurple,
                  //         foregroundColor: ColorsConst.violet,
                  //         shape: RoundedRectangleBorder(
                  //           borderRadius: BorderRadius.circular(8.0),
                  //         ),
                  //       ),
                  //       onPressed: () async {
                  //         Uri uri;
                  //
                  //         // if (Platform.isIOS) {
                  //         //   // Apple Maps
                  //         //   uri = Uri.parse(
                  //         //     "http://maps.apple.com/?q=$latitude,$longitude",
                  //         //   );
                  //         // } else {
                  //         //   // Google Maps
                  //         //   uri = Uri.parse(
                  //         //     "https://www.google.com/maps/search/?api=1&query=$latitude,$longitude",
                  //         //   );
                  //         // }
                  //
                  //         // if (await canLaunchUrl(uri)) {
                  //         //   await launchUrl(
                  //         //     uri,
                  //         //     mode: LaunchMode.externalApplication,
                  //         //   );
                  //         // } else {
                  //         //   showCustomSnackBar(
                  //         //     message: "Could not open the map.",
                  //         //   );
                  //         // }
                  //       },
                  //       child: const Text(
                  //         "View Map",
                  //         style: TextStyle(
                  //           fontSize: 13.0,
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //     ),
                  //   ],
                  // ),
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
