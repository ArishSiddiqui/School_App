import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/execution_room_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionRoomDetailPage extends ConsumerStatefulWidget {
  // final Map<String, dynamic> roomData;
  const ExecutionRoomDetailPage({
    // required this.roomData,
    super.key,
  });

  @override
  ConsumerState<ExecutionRoomDetailPage> createState() =>
      _ExecutionRoomDetailPageState();
}

class _ExecutionRoomDetailPageState
    extends ConsumerState<ExecutionRoomDetailPage> {
  @override
  void initState() {
    super.initState();
    initialize();
  }

  initialize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // final notifier = ref.read(executionRoomProvider.notifier);
      // notifier.updateVideoAndThumbnailPath(
      //   thumbnailPath: widget.roomData["roomvideoThumbnail"],
      //   videoPath: widget.roomData["roomvideo"] ?? "",
      // );
      // notifier.getWalls(widget.roomData["wallIDs"] as List<String>);
    });
  }

  @override
  Widget build(BuildContext context) {
    // final bool isSynced = widget.roomData["isSynced"];
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Class"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: Consumer(
            builder: (context, ref, _) {
              // final state = ref.watch(executionRoomProvider);
              // final notifier = ref.read(executionRoomProvider.notifier);
              return ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "name",
                                // widget.roomData["roomtype"]["name"],
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  color: ColorsConst.textBlack,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            SvgPicture.asset(AssetIcons.schoolBuilding),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16.0),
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
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "roomname",
                                // widget.roomData["roomname"],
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
                      ),
                      const SizedBox(height: 16.0),
                      QuestionText(
                        text: "Pre Room Video",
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                        text: "Post Room Video",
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                    ],
                  ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 3,
                    // itemCount: state.walls.length,
                    itemBuilder: (context, index) {
                      return WallTile(
                        wall: {},
                        // wall: state.walls[index],
                        isSynced: false,
                        // isSynced: isSynced,
                        onTileTap: () => Head.to(AppPages.executionWall),
                        // => notifier.goToWallPage(
                        //   roomData: widget.roomData,
                        //   wallData: state.walls[index],
                        // ),
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
