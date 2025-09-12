import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../../../../core/utils/custom_utils.dart';
import '../presentor/execution_wall_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionWallPage extends ConsumerStatefulWidget {
  // final Map<String, dynamic> roomData;
  // final Map<String, dynamic> wallData;
  const ExecutionWallPage({
    // required this.roomData,
    // required this.wallData,
    super.key,
  });

  @override
  ConsumerState<ExecutionWallPage> createState() => ExecutionWallPageState();
}

class ExecutionWallPageState extends ConsumerState<ExecutionWallPage> {
  // final TextEditingController remarkController = TextEditingController();
  // List<Map<String, dynamic>> selectedConditions = [];
  @override
  initState() {
    super.initState();
    initialize();
  }

  initialize() {
    // heightController.text = widget.wallData["wallHeight"]?.toString() ?? "";
    // widthController.text = widget.wallData["wallWidth"]?.toString() ?? "";
    // remarkController.text = widget.wallData["wallCondition"];
    // selectedConditions = (widget.wallData["wallConditions"] as List? ?? [])
    //     .map<Map<String, dynamic>>((c) => Map<String, dynamic>.from(c))
    //     .toList();
    // WidgetsBinding.instance.addPostFrameCallback((_) async {
    //   final notifier = ref.read(executionWallProvider.notifier);
    //   await notifier.getWallData(wallID: widget.wallData["mobilewallcode"]);
    // });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final bool isSynced = widget.roomData["isSynced"];
    // final state = ref.watch(executionWallProvider);
    // final notifier = ref.read(executionWallProvider.notifier);
    return Scaffold(
      appBar: CustomAppBar(
        showBackButton: true,
        title: "wallDirection Wall",
        // title: "${widget.wallData["wallDirection"]} Wall",
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child:
              // state.status == ApiStatus.loading
              //     ? const CustomLoader()
              //     :
              ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16.0),
                      border: const Border(
                        bottom: BorderSide(
                          color: ColorsConst.purple,
                          width: 2.0,
                        ),
                      ),
                      color: ColorsConst.lightPurple,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "wallDirection",
                                // "${widget.wallData["wallDirection"]}",
                                style: const TextStyle(
                                  fontSize: 20.0,
                                  color: ColorsConst.textDarkBlack,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SvgPicture.asset(AssetIcons.wall),
                          ],
                        ),
                        const SizedBox(height: 8.0),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                "roomname",
                                // "${widget.roomData["roomtype"]["name"]} - ${widget.roomData["roomname"]}",
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  color: ColorsConst.textBlack,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SvgPicture.asset(AssetIcons.classRoom),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  QuestionText(
                    text: "Wall Monitoring",
                    sndWidget: SvgPicture.asset(AssetIcons.video),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: GestureDetector(
                        // onTap:
                        //     widget.roomData["roomvideo"] != null &&
                        //         widget.roomData["roomvideo"].isNotEmpty
                        //     ? () => notifier.viewVideo(
                        //         path: widget.roomData["roomvideo"],
                        //       )
                        //     : state.uploadingVideo
                        //     ? null
                        //     : () => notifier.pickVideo(widget.roomData),
                        child: DottedBorder(
                          radius: const Radius.circular(10.0),
                          borderType: BorderType.RRect,
                          strokeWidth: 0.5,
                          color: ColorsConst.purple,
                          dashPattern: const [8, 2],
                          child: Container(
                            padding: EdgeInsets.all(
                              // state.thumbnailPath.isNotEmpty &&
                              //         !state.uploadingVideo
                              //     ? 4.0
                              //     :
                              16.0,
                            ),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              // image:
                              //     state.thumbnailPath.isNotEmpty &&
                              //         !state.uploadingVideo
                              //     ? DecorationImage(
                              //         image: FileImage(
                              //           File(state.thumbnailPath),
                              //         ),
                              //         fit: BoxFit.cover,
                              //       )
                              //     : null,
                              borderRadius: BorderRadius.circular(10.0),
                              color: ColorsConst.lightPurple,
                            ),
                            child:
                                // state.compressionProgress != null
                                //     ? Column(
                                //         crossAxisAlignment:
                                //             CrossAxisAlignment.center,
                                //         mainAxisAlignment:
                                //             MainAxisAlignment.center,
                                //         children: [
                                //           LinearProgressIndicator(
                                //             value:
                                //                 (state.compressionProgress!
                                //                     .toInt()) /
                                //                 100,
                                //             color: ColorsConst.violet,
                                //           ),
                                //           const SizedBox(height: 8.0),
                                //           Row(
                                //             children: [
                                //               const Expanded(
                                //                 child: Text(
                                //                   "Compressing...",
                                //                   style: TextStyle(
                                //                     color: ColorsConst
                                //                         .textDarkBlack,
                                //                     fontWeight: FontWeight.w500,
                                //                   ),
                                //                 ),
                                //               ),
                                //               Text(
                                //                 "${state.compressionProgress?.toInt()}%",
                                //                 style: const TextStyle(
                                //                   color: ColorsConst.violet,
                                //                   fontWeight: FontWeight.w500,
                                //                 ),
                                //               ),
                                //             ],
                                //           ),
                                //         ],
                                //       )
                                //     : state.uploadingVideo
                                //     ? const CustomLoader()
                                //     : state.thumbnailPath.isNotEmpty
                                //     ? isSynced
                                //           ? null
                                //           : Stack(
                                //               children: [
                                //                 Positioned(
                                //                   right: 0.0,
                                //                   child: IconButton(
                                //                     style: IconButton.styleFrom(
                                //                       backgroundColor:
                                //                           ColorsConst.black
                                //                               .withValues(
                                //                                 alpha: 0.4,
                                //                               ),
                                //                     ),
                                //                     onPressed: () =>
                                //                         notifier.pickVideo(
                                //                           widget.roomData,
                                //                         ),
                                //                     icon: const Icon(
                                //                       Icons.cached_rounded,
                                //                       color: ColorsConst.white,
                                //                     ),
                                //                   ),
                                //                 ),
                                //               ],
                                //             )
                                //     :
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SvgPicture.asset(AssetIcons.uploadVieo),
                                    const SizedBox(height: 8.0),
                                    const Text(
                                      "Upload Video",
                                      style: TextStyle(
                                        color: ColorsConst.violet,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  QuestionText(
                    text: "Wall Photos",
                    sndWidget: SvgPicture.asset(AssetIcons.images),
                  ),
                  const SizedBox(height: 16.0),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 2,
                    // state.wallImages.length < 6 && !isSynced
                    //     ? state.wallImages.length + 1
                    //     : state.wallImages.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 4.0,
                          mainAxisSpacing: 4.0,
                        ),
                    itemBuilder: (context, index) =>
                        // state.wallImages.length < 6 &&
                        //     index == state.wallImages.length
                        // ?
                        GestureDetector(
                          // onTap: notifier.pickImage,
                          child: DottedBorder(
                            radius: const Radius.circular(8.0),
                            borderType: BorderType.RRect,
                            strokeWidth: 0.5,
                            color: ColorsConst.purple,
                            dashPattern: const [8, 2],
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.0),
                                color: ColorsConst.lightPurple,
                              ),
                              child: Column(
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
                              ),
                            ),
                          ),
                        ),
                    // : GestureDetector(
                    //     // onTap: () => notifier.goToImageViewerPage(
                    //     //   state.wallImages[index]["imagePath"],
                    //     // ),
                    //     child: Container(
                    //       decoration: BoxDecoration(
                    //         borderRadius: BorderRadius.circular(8.0),
                    //         border: Border.all(
                    //           color: ColorsConst.violet.withValues(
                    //             alpha: 0.15,
                    //           ),
                    //         ),
                    //         // image: DecorationImage(
                    //         //   image: FileImage(
                    //         //     File(state.wallImages[index]["imagePath"]),
                    //         //   ),
                    //         //   fit: BoxFit.cover,
                    //         // ),
                    //       ),
                    //       child: isSynced
                    //           ? null
                    //           : Stack(
                    //               children: [
                    //                 Positioned(
                    //                   right: 0.0,
                    //                   child: IconButton(
                    //                     style: IconButton.styleFrom(
                    //                       backgroundColor: ColorsConst.black
                    //                           .withValues(alpha: 0.4),
                    //                     ),
                    //                     onPressed: () {},
                    //                     // =>
                    //                     //     notifier.deleteImage(index),
                    //                     icon: const Icon(
                    //                       Icons.delete_outline_rounded,
                    //                       color: ColorsConst.white,
                    //                     ),
                    //                   ),
                    //                 ),
                    //               ],
                    //             ),
                    //     ),
                    //   ),
                  ),
                  const SizedBox(height: 16.0),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 3,
                    // itemCount: state.walls.length,
                    itemBuilder: (context, index) {
                      return PanelTile(
                        panel: {},
                        // wall: state.walls[index],
                        // isSynced: isSynced,
                        onTileTap: () async {
                          final code = await Head.to(AppPages.qrScanner);
                          CustomLogger.p(code);
                          if (code.toString() == "1111") {
                            Head.to(AppPages.executionPanel);
                          } else {
                            showCustomSnackBar(
                              message:
                                  "Barcode mismatch — the scanned code doesn't match.",
                            );
                          }
                        },
                        // => notifier.goToWallPage(
                        //   roomData: widget.roomData,
                        //   wallData: state.walls[index],
                        // ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                  ),
                ],
              ),
        ),
      ),
    );
  }
}
