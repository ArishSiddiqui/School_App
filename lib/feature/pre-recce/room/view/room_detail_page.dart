import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/room_riverpod.dart';
import 'widgets/widgets.dart';

class RoomDetailPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> roomData;
  const RoomDetailPage({required this.roomData, super.key});

  @override
  ConsumerState<RoomDetailPage> createState() => _RoomDetailPageState();
}

class _RoomDetailPageState extends ConsumerState<RoomDetailPage> {
  @override
  void initState() {
    super.initState();
    initialize();
  }

  initialize() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(roomProvider.notifier);
      notifier.updateVideoAndThumbnailPath(
        thumbnailPath: widget.roomData["roomvideoThumbnail"],
        videoPath: widget.roomData["roomvideo"] ?? "",
      );
      notifier.getWalls(widget.roomData["wallIDs"] as List<String>);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isSynced = widget.roomData["isSynced"];
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true),
      body: SafeArea(
        child: Consumer(
          builder: (context, ref, _) {
            final state = ref.watch(roomProvider);
            final notifier = ref.read(roomProvider.notifier);
            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${widget.roomData["roomtype"]["name"]} - ${widget.roomData["roomname"]}",
                        style: const TextStyle(
                          fontSize: 20.0,
                          color: ColorsConst.textDarkBlack,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 16.0),
                      const QuestionText(text: "Room Video"),
                      AspectRatio(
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
                              : () => notifier.pickVideo(widget.roomData),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 16.0),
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
                              border: Border.all(
                                color: ColorsConst.primary.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                              color: ColorsConst.primary.withValues(
                                alpha: 0.125,
                              ),
                            ),
                            child: state.compressionProgress != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      LinearProgressIndicator(
                                        value:
                                            (state.compressionProgress!
                                                .toInt()) /
                                            100,
                                        color: ColorsConst.primary,
                                      ),
                                      const SizedBox(height: 8.0),
                                      Row(
                                        children: [
                                          const Expanded(
                                            child: Text(
                                              "Compressing...",
                                              style: TextStyle(
                                                color:
                                                    ColorsConst.textDarkBlack,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            "${state.compressionProgress?.toInt()}%",
                                            style: const TextStyle(
                                              color: ColorsConst.primary,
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
                                                  backgroundColor: ColorsConst
                                                      .black
                                                      .withValues(alpha: 0.4),
                                                ),
                                                onPressed: () => notifier
                                                    .pickVideo(widget.roomData),
                                                icon: const Icon(
                                                  Icons.cached_rounded,
                                                  color: ColorsConst.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                : const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.videocam_rounded,
                                        color: ColorsConst.primary,
                                        size: 36.0,
                                      ),
                                      SizedBox(height: 8.0),
                                      Text(
                                        "Video Upload",
                                        style: TextStyle(
                                          color: ColorsConst.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: state.walls.length,
                  itemBuilder: (context, index) {
                    return WallTile(
                      wall: state.walls[index],
                      isSynced: isSynced,
                      onDeleteTap: () => notifier.deleteWall(
                        id: state.walls[index]["mobilewallcode"],
                        roomData: widget.roomData,
                      ),
                      onTileTap: () => notifier.goToWallPage(
                        roomData: widget.roomData,
                        wallData: state.walls[index],
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 8.0),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
