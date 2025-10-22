import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/wall_riverpod.dart';
import 'widgets/widgets.dart';

class AddObjectPage extends ConsumerWidget {
  final Map<String, dynamic> wallData;
  final bool isSynced;
  final String folderAppendedPath;
  AddObjectPage({
    required this.wallData,
    required this.isSynced,
    required this.folderAppendedPath,
    super.key,
  });

  final GlobalKey aiAreaKey = GlobalKey();
  final GlobalKey aiAreaWDKey = GlobalKey();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(wallProvider);
    final notifier = ref.read(wallProvider.notifier);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        showBackButton: true,
        actions: isSynced
            ? null
            : [
                IconButton(
                  onPressed: state.status == ApiStatus.loading
                      ? null
                      : () => showModalBottomSheet(
                          backgroundColor: ColorsConst.white,
                          isScrollControlled: true,
                          constraints: BoxConstraints(
                            maxHeight: screenHeight! * 0.8,
                          ),
                          isDismissible: false,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(24.0),
                          ),
                          context: context,
                          builder: (context) => AddObjectForm(
                            wallData: wallData,
                            folderAppendedPath: folderAppendedPath,
                            wallHeight: state.height!,
                            wallWidth: state.width!,
                          ),
                        ),
                  icon: const Icon(Icons.add, color: ColorsConst.violet),
                  tooltip: "Add Obstacle",
                ),
              ],
      ),
      floatingActionButton: state.status == ApiStatus.loading || isSynced
          ? null
          : FloatingActionButton.extended(
              onPressed: () => notifier.updateAdditionalWallData(
                wallData: wallData,
                widgetKey: aiAreaKey,
                wDWidgetKey: aiAreaWDKey,
                folderAppendedPath: folderAppendedPath,
              ),
              backgroundColor: ColorsConst.violet,
              foregroundColor: ColorsConst.white,
              icon: const Icon(Icons.sync_rounded),
              label: const Text(
                "Update",
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: QuestionText(
                text: "Wall Measurement Photo",
                sndWidget: SvgPicture.asset(AssetIcons.images),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    contentPadding: const EdgeInsets.all(0),
                    value: true,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    title: const Text(
                      "App Image",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: ColorsConst.textBlack,
                      ),
                    ),
                    groupValue: state.isAIImage,
                    onChanged: isSynced ? null : notifier.updateAIImageValue,
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool>(
                    contentPadding: const EdgeInsets.all(0),
                    value: false,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    title: const Text(
                      "Upload Image",
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: ColorsConst.textBlack,
                      ),
                    ),
                    groupValue: state.isAIImage,
                    onChanged: isSynced ? null : notifier.updateAIImageValue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            AspectRatio(
              aspectRatio: 1,
              child: state.isAIImage
                  ? Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                        color: ColorsConst.bgGrey,
                      ),
                      child: state.height == null || state.width == null
                          ? null
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                final parentWidth = constraints.maxWidth;
                                final parentHeight = constraints.maxHeight;

                                final rectWidth = state.width!;
                                final rectHeight = state.height!;

                                // Scale factor so rectangle fits inside container
                                final scale = [
                                  parentWidth / rectWidth,
                                  parentHeight / rectHeight,
                                ].reduce((a, b) => a < b ? a : b);
                                final scaledWidth = rectWidth * scale;
                                final scaledHeight = rectHeight * scale;

                                return InteractiveViewer(
                                  minScale: scale > 1 ? 0.5 : scale,
                                  maxScale: scale * 9.0,
                                  boundaryMargin: const EdgeInsets.all(
                                    double.infinity,
                                  ),
                                  child: Center(
                                    child: Transform.scale(
                                      scale: scale > 1 ? 0.5 : scale,
                                      child: RepaintBoundary(
                                        key: aiAreaWDKey,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            // Height Label
                                            RotatedBox(
                                              quarterTurns: -1,
                                              child: Container(
                                                width: scaledHeight,
                                                decoration: const BoxDecoration(
                                                  border: Border(
                                                    left: BorderSide(
                                                      color:
                                                          ColorsConst.iconGrey,
                                                    ),
                                                    right: BorderSide(
                                                      color:
                                                          ColorsConst.iconGrey,
                                                    ),
                                                  ),
                                                ),
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.arrow_back_rounded,
                                                      size: 16.0,
                                                      color:
                                                          ColorsConst.iconGrey,
                                                    ),
                                                    const Spacer(),
                                                    Text(
                                                      "$rectHeight in",
                                                      style: const TextStyle(
                                                        color: ColorsConst
                                                            .iconGrey,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                    const Spacer(),
                                                    const Icon(
                                                      Icons
                                                          .arrow_forward_rounded,
                                                      size: 16.0,
                                                      color:
                                                          ColorsConst.iconGrey,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  // Width Label
                                                  Container(
                                                    width: scaledWidth,
                                                    decoration:
                                                        const BoxDecoration(
                                                          border: Border(
                                                            left: BorderSide(
                                                              color: ColorsConst
                                                                  .iconGrey,
                                                            ),
                                                            right: BorderSide(
                                                              color: ColorsConst
                                                                  .iconGrey,
                                                            ),
                                                          ),
                                                        ),
                                                    child: Row(
                                                      children: [
                                                        const Icon(
                                                          Icons
                                                              .arrow_back_rounded,
                                                          size: 16.0,
                                                          color: ColorsConst
                                                              .iconGrey,
                                                        ),
                                                        const Spacer(),
                                                        Text(
                                                          "$rectWidth in",
                                                          style: const TextStyle(
                                                            color: ColorsConst
                                                                .iconGrey,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                        const Spacer(),
                                                        const Icon(
                                                          Icons
                                                              .arrow_forward_rounded,
                                                          size: 16.0,
                                                          color: ColorsConst
                                                              .iconGrey,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Stack(
                                                    // clipBehavior: Clip.none,
                                                    children: [
                                                      // Beneath layer without dimensions
                                                      RepaintBoundary(
                                                        key: aiAreaKey,
                                                        child: Container(
                                                          height: scaledHeight,
                                                          width: scaledWidth,
                                                          decoration: const BoxDecoration(
                                                            color: ColorsConst
                                                                .white,
                                                            boxShadow: [
                                                              BoxShadow(
                                                                offset: Offset(
                                                                  2,
                                                                  2,
                                                                ),
                                                                blurRadius: 4.0,
                                                                spreadRadius:
                                                                    0.0,
                                                                color: ColorsConst
                                                                    .disabledGrey,
                                                              ),
                                                            ],
                                                          ),
                                                          child: Stack(
                                                            children: state
                                                                .objects
                                                                .map<Widget>(
                                                                  (
                                                                    o,
                                                                  ) => Positioned(
                                                                    left:
                                                                        scale *
                                                                        o["left"],
                                                                    bottom:
                                                                        scale *
                                                                        o["bottom"],
                                                                    child: Container(
                                                                      color:
                                                                          o["billable"] ??
                                                                              false
                                                                          ? ColorsConst.sFYellow
                                                                          : ColorsConst.black,
                                                                      height:
                                                                          scale *
                                                                          o["height"],
                                                                      width:
                                                                          scale *
                                                                          o["Width"],
                                                                    ),
                                                                  ),
                                                                )
                                                                .toList(),
                                                          ),
                                                        ),
                                                      ),
                                                      // Top layer with dimensions
                                                      RepaintBoundary(
                                                        child: Container(
                                                          height: scaledHeight,
                                                          width: scaledWidth,
                                                          decoration:
                                                              const BoxDecoration(
                                                                color:
                                                                    ColorsConst
                                                                        .white,
                                                              ),
                                                          child: Stack(
                                                            children: state.objects.map<Widget>((
                                                              o,
                                                            ) {
                                                              final double
                                                              height =
                                                                  o["height"]
                                                                      ?.toDouble() ??
                                                                  0.0;
                                                              final double
                                                              width =
                                                                  o["Width"]
                                                                      ?.toDouble() ??
                                                                  0.0;
                                                              final double
                                                              textScale =
                                                                  ((height +
                                                                              width) /
                                                                          200)
                                                                      .clamp(
                                                                        0.6,
                                                                        1.2,
                                                                      );
                                                              return Positioned(
                                                                left:
                                                                    scale *
                                                                    o["left"],
                                                                bottom:
                                                                    scale *
                                                                    o["bottom"],
                                                                child: Container(
                                                                  color:
                                                                      o["billable"] ??
                                                                          false
                                                                      ? ColorsConst
                                                                            .sFYellow
                                                                      : ColorsConst
                                                                            .black,
                                                                  height:
                                                                      scale *
                                                                      height,
                                                                  width:
                                                                      scale *
                                                                      width,
                                                                  child: Stack(
                                                                    alignment:
                                                                        Alignment
                                                                            .center,
                                                                    clipBehavior:
                                                                        Clip.none,
                                                                    children: [
                                                                      // Position of Object
                                                                      if (o["top"] >
                                                                          0.0) ...[
                                                                        Positioned(
                                                                          top:
                                                                              -15.0 *
                                                                              textScale,
                                                                          child: Text(
                                                                            "(T: ${o["top"]}\")",
                                                                            style: TextStyle(
                                                                              fontSize:
                                                                                  10.0 *
                                                                                  textScale,
                                                                              color: ColorsConst.black,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                      if (o["left"] >
                                                                          0.0) ...[
                                                                        Positioned(
                                                                          left:
                                                                              -30.0 *
                                                                              textScale,
                                                                          child: RotatedBox(
                                                                            quarterTurns:
                                                                                -1,
                                                                            child: Text(
                                                                              "(L: ${o["left"]}\")",
                                                                              style: TextStyle(
                                                                                fontSize:
                                                                                    10.0 *
                                                                                    textScale,
                                                                                color: ColorsConst.black,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                      if (o["right"] >
                                                                          0.0) ...[
                                                                        Positioned(
                                                                          right:
                                                                              -30.0 *
                                                                              textScale,
                                                                          child: RotatedBox(
                                                                            quarterTurns:
                                                                                -1,
                                                                            child: Text(
                                                                              "(R: ${o["right"]}\")",
                                                                              style: TextStyle(
                                                                                fontSize:
                                                                                    10.0 *
                                                                                    textScale,
                                                                                color: ColorsConst.black,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                      if (o["bottom"] >
                                                                          0.0) ...[
                                                                        Positioned(
                                                                          bottom:
                                                                              -15.0 *
                                                                              textScale,
                                                                          child: Text(
                                                                            "(B: ${o["bottom"]}\")",
                                                                            style: TextStyle(
                                                                              fontSize:
                                                                                  10.0 *
                                                                                  textScale,
                                                                              color: ColorsConst.black,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ],
                                                                      Column(
                                                                        mainAxisSize:
                                                                            MainAxisSize.min,
                                                                        children: [
                                                                          FittedBox(
                                                                            child: Text(
                                                                              o["objectType"]["name"],
                                                                              style: const TextStyle(
                                                                                color: ColorsConst.white,
                                                                                fontWeight: FontWeight.bold,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          // Dimenssion of Object
                                                                          FittedBox(
                                                                            child: Text(
                                                                              "H: $height\", W: $width\"",
                                                                              style: const TextStyle(
                                                                                color: ColorsConst.white,
                                                                                fontWeight: FontWeight.w500,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            }).toList(),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        // Stack(
                                        //   clipBehavior: Clip.none,
                                        //   children: [
                                        //     // Beneath layer without dimensions
                                        //     RepaintBoundary(
                                        //       key: aiAreaKey,
                                        //       child: Container(
                                        //         height: scaledHeight,
                                        //         width: scaledWidth,
                                        //         decoration: const BoxDecoration(
                                        //           color: ColorsConst.white,
                                        //           boxShadow: [
                                        //             BoxShadow(
                                        //               offset: Offset(2, 2),
                                        //               blurRadius: 4.0,
                                        //               spreadRadius: 0.0,
                                        //               color: ColorsConst
                                        //                   .disabledGrey,
                                        //             ),
                                        //           ],
                                        //         ),
                                        //         child: Stack(
                                        //           children: state.objects
                                        //               .map<Widget>(
                                        //                 (o) => Positioned(
                                        //                   left:
                                        //                       scale * o["left"],
                                        //                   bottom:
                                        //                       scale *
                                        //                       o["bottom"],
                                        //                   child: Container(
                                        //                     color:
                                        //                         o["billable"] ??
                                        //                             false
                                        //                         ? ColorsConst
                                        //                               .sFYellow
                                        //                         : ColorsConst
                                        //                               .black,
                                        //                     height:
                                        //                         scale *
                                        //                         o["height"],
                                        //                     width:
                                        //                         scale *
                                        //                         o["Width"],
                                        //                   ),
                                        //                 ),
                                        //               )
                                        //               .toList(),
                                        //         ),
                                        //       ),
                                        //     ),
                                        //     // Top layer with dimensions
                                        //     RepaintBoundary(
                                        //       child: Container(
                                        //         height: scaledHeight,
                                        //         width: scaledWidth,
                                        //         decoration: const BoxDecoration(
                                        //           color: ColorsConst.white,
                                        //         ),
                                        //         child: Stack(
                                        //           children: state.objects.map<Widget>((
                                        //             o,
                                        //           ) {
                                        //             final double height =
                                        //                 o["height"]
                                        //                     ?.toDouble() ??
                                        //                 0.0;
                                        //             final double width =
                                        //                 o["Width"]
                                        //                     ?.toDouble() ??
                                        //                 0.0;
                                        //             final double textScale =
                                        //                 ((height + width) / 200)
                                        //                     .clamp(0.6, 1.2);
                                        //             return Positioned(
                                        //               left: scale * o["left"],
                                        //               bottom:
                                        //                   scale * o["bottom"],
                                        //               child: Container(
                                        //                 color:
                                        //                     o["billable"] ??
                                        //                         false
                                        //                     ? ColorsConst
                                        //                           .sFYellow
                                        //                     : ColorsConst.black,
                                        //                 height: scale * height,
                                        //                 width: scale * width,
                                        //                 child: Stack(
                                        //                   alignment:
                                        //                       Alignment.center,
                                        //                   clipBehavior:
                                        //                       Clip.none,
                                        //                   children: [
                                        //                     // Position of Object
                                        //                     if (o["top"] >
                                        //                         0.0) ...[
                                        //                       Positioned(
                                        //                         top:
                                        //                             -15.0 *
                                        //                             textScale,
                                        //                         child: Text(
                                        //                           "(T: ${o["top"]}\")",
                                        //                           style: TextStyle(
                                        //                             fontSize:
                                        //                                 10.0 *
                                        //                                 textScale,
                                        //                             color: ColorsConst
                                        //                                 .black,
                                        //                           ),
                                        //                         ),
                                        //                       ),
                                        //                     ],
                                        //                     if (o["left"] >
                                        //                         0.0) ...[
                                        //                       Positioned(
                                        //                         left:
                                        //                             -30.0 *
                                        //                             textScale,
                                        //                         child: RotatedBox(
                                        //                           quarterTurns:
                                        //                               -1,
                                        //                           child: Text(
                                        //                             "(L: ${o["left"]}\")",
                                        //                             style: TextStyle(
                                        //                               fontSize:
                                        //                                   10.0 *
                                        //                                   textScale,
                                        //                               color: ColorsConst
                                        //                                   .black,
                                        //                             ),
                                        //                           ),
                                        //                         ),
                                        //                       ),
                                        //                     ],
                                        //                     if (o["right"] >
                                        //                         0.0) ...[
                                        //                       Positioned(
                                        //                         right:
                                        //                             -30.0 *
                                        //                             textScale,
                                        //                         child: RotatedBox(
                                        //                           quarterTurns:
                                        //                               -1,
                                        //                           child: Text(
                                        //                             "(R: ${o["right"]}\")",
                                        //                             style: TextStyle(
                                        //                               fontSize:
                                        //                                   10.0 *
                                        //                                   textScale,
                                        //                               color: ColorsConst
                                        //                                   .black,
                                        //                             ),
                                        //                           ),
                                        //                         ),
                                        //                       ),
                                        //                     ],
                                        //                     if (o["bottom"] >
                                        //                         0.0) ...[
                                        //                       Positioned(
                                        //                         bottom:
                                        //                             -15.0 *
                                        //                             textScale,
                                        //                         child: Text(
                                        //                           "(B: ${o["bottom"]}\")",
                                        //                           style: TextStyle(
                                        //                             fontSize:
                                        //                                 10.0 *
                                        //                                 textScale,
                                        //                             color: ColorsConst
                                        //                                 .black,
                                        //                           ),
                                        //                         ),
                                        //                       ),
                                        //                     ],
                                        //                     Column(
                                        //                       mainAxisSize:
                                        //                           MainAxisSize
                                        //                               .min,
                                        //                       children: [
                                        //                         FittedBox(
                                        //                           child: Text(
                                        //                             o["objectType"]["name"],
                                        //                             style: const TextStyle(
                                        //                               color: ColorsConst
                                        //                                   .white,
                                        //                               fontWeight:
                                        //                                   FontWeight
                                        //                                       .bold,
                                        //                             ),
                                        //                           ),
                                        //                         ),
                                        //                         // Dimenssion of Object
                                        //                         FittedBox(
                                        //                           child: Text(
                                        //                             "H: $height\", W: $width\"",
                                        //                             style: const TextStyle(
                                        //                               color: ColorsConst
                                        //                                   .white,
                                        //                               fontWeight:
                                        //                                   FontWeight
                                        //                                       .w500,
                                        //                             ),
                                        //                           ),
                                        //                         ),
                                        //                       ],
                                        //                     ),
                                        //                   ],
                                        //                 ),
                                        //               ),
                                        //             );
                                        //           }).toList(),
                                        //         ),
                                        //       ),
                                        //     ),

                                        //     // --- Width Label ---
                                        //     Positioned(
                                        //       top: -20,
                                        //       left: 0,
                                        //       right: 0,
                                        //       child: Container(
                                        //         decoration: const BoxDecoration(
                                        //           border: Border(
                                        //             left: BorderSide(
                                        //               color:
                                        //                   ColorsConst.iconGrey,
                                        //             ),
                                        //             right: BorderSide(
                                        //               color:
                                        //                   ColorsConst.iconGrey,
                                        //             ),
                                        //           ),
                                        //         ),
                                        //         child: Row(
                                        //           children: [
                                        //             const Icon(
                                        //               Icons.arrow_back_rounded,
                                        //               size: 16.0,
                                        //               color:
                                        //                   ColorsConst.iconGrey,
                                        //             ),
                                        //             const Spacer(),
                                        //             Text(
                                        //               "$rectWidth in",
                                        //               style: const TextStyle(
                                        //                 color: ColorsConst
                                        //                     .textDarkBlack,
                                        //                 fontSize: 12,
                                        //               ),
                                        //             ),
                                        //             const Spacer(),
                                        //             const Icon(
                                        //               Icons
                                        //                   .arrow_forward_rounded,
                                        //               size: 16.0,
                                        //               color:
                                        //                   ColorsConst.iconGrey,
                                        //             ),
                                        //           ],
                                        //         ),
                                        //       ),
                                        //     ),

                                        //     // --- Height Label ---
                                        //     Positioned(
                                        //       left: -20,
                                        //       top: 0,
                                        //       bottom: 0,
                                        //       child: RotatedBox(
                                        //         quarterTurns: -1,
                                        //         child: Container(
                                        //           decoration:
                                        //               const BoxDecoration(
                                        //                 border: Border(
                                        //                   left: BorderSide(
                                        //                     color: ColorsConst
                                        //                         .iconGrey,
                                        //                   ),
                                        //                   right: BorderSide(
                                        //                     color: ColorsConst
                                        //                         .iconGrey,
                                        //                   ),
                                        //                 ),
                                        //               ),
                                        //           child: Row(
                                        //             children: [
                                        //               const Icon(
                                        //                 Icons
                                        //                     .arrow_back_rounded,
                                        //                 size: 16.0,
                                        //                 color: ColorsConst
                                        //                     .iconGrey,
                                        //               ),
                                        //               const Spacer(),
                                        //               Text(
                                        //                 "$rectHeight in",
                                        //                 style: const TextStyle(
                                        //                   color: ColorsConst
                                        //                       .textDarkBlack,
                                        //                   fontSize: 12,
                                        //                 ),
                                        //               ),
                                        //               const Spacer(),
                                        //               const Icon(
                                        //                 Icons
                                        //                     .arrow_forward_rounded,
                                        //                 size: 16.0,
                                        //                 color: ColorsConst
                                        //                     .iconGrey,
                                        //               ),
                                        //             ],
                                        //           ),
                                        //         ),
                                        //       ),
                                        //     ),
                                        //   ],
                                        // ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    )
                  : GestureDetector(
                      onTap: state.measurementImagePath.isNotEmpty
                          ? () => notifier.goToImageViewerPage(
                              state.measurementImagePath,
                            )
                          : () => notifier.pickMeasurementImage(
                              folderAppendedPath: folderAppendedPath,
                            ),
                      child: DottedBorder(
                        radius: const Radius.circular(8.0),
                        borderType: BorderType.RRect,
                        strokeWidth: 0.5,
                        color: ColorsConst.purple,
                        dashPattern: const [8, 2],
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: state.measurementImagePath.isEmpty
                                ? null
                                : DecorationImage(
                                    image: FileImage(
                                      File(state.measurementImagePath),
                                    ),
                                    fit: BoxFit.cover,
                                  ),
                            borderRadius: BorderRadius.circular(8.0),
                            color: state.measurementImagePath.isEmpty
                                ? ColorsConst.lightPurple
                                : null,
                          ),
                          child: state.measurementImagePath.isEmpty
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add,
                                      color: ColorsConst.violet.withValues(
                                        alpha: 0.5,
                                      ),
                                    ),
                                    Text(
                                      "Add Photo",
                                      style: TextStyle(
                                        color: ColorsConst.violet.withValues(
                                          alpha: 0.5,
                                        ),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                )
                              : Stack(
                                  children: [
                                    Positioned(
                                      right: 0.0,
                                      child: IconButton(
                                        style: IconButton.styleFrom(
                                          backgroundColor: ColorsConst.black
                                              .withValues(alpha: 0.4),
                                        ),
                                        onPressed: () =>
                                            notifier.pickMeasurementImage(
                                              folderAppendedPath:
                                                  folderAppendedPath,
                                            ),
                                        icon: const Icon(
                                          Icons.cached_rounded,
                                          color: ColorsConst.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 80.0),
                itemBuilder: (context, index) => ObjectTile(
                  isSynced: isSynced,
                  object: state.objects[index],
                  onDeleteTap: () => notifier.deleteObject(
                    object: state.objects[index],
                    wallData: wallData,
                  ),
                  onEditTap: () => showModalBottomSheet(
                    backgroundColor: ColorsConst.white,
                    isScrollControlled: true,
                    constraints: BoxConstraints(maxHeight: screenHeight! * 0.8),
                    isDismissible: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(24.0),
                    ),
                    context: context,
                    builder: (context) => AddObjectForm(
                      wallData: wallData,
                      folderAppendedPath: folderAppendedPath,
                      wallHeight: state.height!,
                      wallWidth: state.width!,
                      objectData: state.objects[index],
                    ),
                  ),
                ),
                separatorBuilder: (_, __) =>
                    const Divider(height: 0.0, color: ColorsConst.borderGrey),
                itemCount: state.objects.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
