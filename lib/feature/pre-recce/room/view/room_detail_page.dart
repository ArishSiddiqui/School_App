import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/room_riverpod.dart';
import 'widgets/widgets.dart';

class RoomDetailPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  final String folderAppendedPath;
  const RoomDetailPage({
    required this.roomData,
    required this.folderAppendedPath,
    super.key,
  });

  @override
  ConsumerState<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends ConsumerState<RoomDetailPage> {
  late String folderAppendedPath;
  @override
  void initState() {
    super.initState();
    initialize();
  }

  initialize() {
    folderAppendedPath =
        "${widget.folderAppendedPath}/${widget.roomData["mobileroomcode"]}";
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(roomProvider.notifier);
      notifier.updateVideoAndThumbnailPath(
        thumbnailPath: widget.roomData["roomvideoThumbnail"],
        videoPath: widget.roomData["roomvideo"] ?? "",
      );
      notifier.getWalls(widget.roomData);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isSynced = widget.roomData["isSynced"] ?? false;
    final bool isRework = widget.roomData["isRework"] ?? false;
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Add Class"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: Consumer(
            builder: (context, ref, _) {
              final state = ref.watch(roomProvider);
              final notifier = ref.read(roomProvider.notifier);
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
                                widget.roomData["roomtype"]["name"],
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
                                widget.roomData["roomname"],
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
                        text: "Room Video",
                        sndWidget: SvgPicture.asset(AssetIcons.video),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: GestureDetector(
                            onTap:
                                widget.roomData["roomvideo"] != null &&
                                    widget.roomData["roomvideo"].isNotEmpty
                                ? () => notifier.viewVideo(
                                    path: widget.roomData["roomvideo"],
                                  )
                                : state.uploadingVideo
                                ? null
                                : () => notifier.pickVideo(
                                    roomData: widget.roomData,
                                    folderAppendedPath: folderAppendedPath,
                                  ),
                            child: DottedBorder(
                              radius: const Radius.circular(10.0),
                              borderType: BorderType.RRect,
                              strokeWidth: 0.5,
                              color: ColorsConst.purple,
                              dashPattern: const [8, 2],
                              child: Container(
                                padding: EdgeInsets.all(
                                  state.thumbnailPath.isNotEmpty &&
                                          !state.uploadingVideo
                                      ? 4.0
                                      : 16.0,
                                ),
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  image:
                                      state.thumbnailPath.isNotEmpty &&
                                          !state.uploadingVideo
                                      ? DecorationImage(
                                          image: FileImage(
                                            File(state.thumbnailPath),
                                          ),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                  borderRadius: BorderRadius.circular(10.0),
                                  color: ColorsConst.lightPurple,
                                ),
                                child: state.compressionProgress != null
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          LinearProgressIndicator(
                                            value:
                                                (state.compressionProgress!
                                                    .toInt()) /
                                                100,
                                            color: ColorsConst.violet,
                                          ),
                                          const SizedBox(height: 8.0),
                                          Row(
                                            children: [
                                              const Expanded(
                                                child: Text(
                                                  "Compressing...",
                                                  style: TextStyle(
                                                    color: ColorsConst
                                                        .textDarkBlack,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                "${state.compressionProgress?.toInt()}%",
                                                style: const TextStyle(
                                                  color: ColorsConst.violet,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      )
                                    : state.uploadingVideo
                                    ? const CustomLoader()
                                    : state.thumbnailPath.isNotEmpty
                                    ? isSynced
                                          ? null
                                          : Stack(
                                              children: [
                                                Positioned(
                                                  right: 0.0,
                                                  child: IconButton(
                                                    style: IconButton.styleFrom(
                                                      backgroundColor:
                                                          ColorsConst.black
                                                              .withValues(
                                                                alpha: 0.4,
                                                              ),
                                                    ),
                                                    onPressed: () =>
                                                        notifier.pickVideo(
                                                          roomData:
                                                              widget.roomData,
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
                                            )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          SvgPicture.asset(
                                            AssetIcons.uploadVieo,
                                          ),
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
                    itemCount: state.walls.length,
                    itemBuilder: (context, index) {
                      return WallTile(
                        key: ValueKey(state.walls[index]["mobilewallcode"]),
                        wall: state.walls[index],
                        isSynced: isSynced,
                        isRework: isRework,
                        // onDeleteTap: () => notifier.deleteWall(
                        //   id: state.walls[index]["mobilewallcode"],
                        //   roomData: widget.roomData,
                        // ),
                        onDeleteTap: () async {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) {
                              return Dialog(
                                insetPadding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 24,
                                ),
                                backgroundColor: Colors.transparent,
                                child: CustomDeleteDialog(
                                  title: "Delete Wall",
                                  message:
                                      "Are you sure you want to delete this wall?",
                                  onDeleteTap: () => notifier.deleteWall(
                                    id: state.walls[index]["mobilewallcode"],
                                    roomData: widget.roomData,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        onTileTap: () => notifier.goToWallPage(
                          roomData: widget.roomData,
                          wallData: state.walls[index],
                          folderAppendedPath: folderAppendedPath,
                        ),
                        onEditDone: () {
                          notifier.getWalls(widget.roomData);
                        },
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
