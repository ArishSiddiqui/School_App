import 'package:can_image/feature/pre-recce/room/view/widgets/custom_delete_Dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/color_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/room_riverpod.dart';
import 'widgets/widgets.dart';

class RoomPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> school;
  const RoomPage({required this.school, super.key});

  @override
  ConsumerState<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends ConsumerState<RoomPage> {
  late String folderAppendedPath;
  @override
  initState() {
    super.initState();
    folderAppendedPath =
        "PreRecce/${widget.school["projectId"]}/${widget.school["planId"]}";
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(roomProvider.notifier)
          .getRoomsBySchoolID(widget.school["schoolId"], school: widget.school),
    );
  }

  Future<T?> showAddRoomBottomSheet<T>({Map<String, dynamic>? room}) {
    return showModalBottomSheet(
      backgroundColor: ColorsConst.white,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: screenHeight! * 0.8),
      isDismissible: false,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.0)),
      context: context,
      builder: (context) =>
          AddRoomForm(schoolID: widget.school["schoolId"], room: room),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roomProvider);
    final notifier = ref.read(roomProvider.notifier);
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Add Class"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: RefreshIndicator(
            child: state.status == ApiStatus.loading
                ? const CustomLoader()
                : state.uploadingRoom
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          spacing: 12.0,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: ColorsConst.indigo.withValues(
                                  alpha: 0.15,
                                ),
                              ),
                              child: const Icon(
                                Icons.file_upload_outlined,
                                color: ColorsConst.indigo,
                              ),
                            ),
                            Expanded(
                              child: Column(
                                spacing: 12.0,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          state.roomName,
                                          style: const TextStyle(
                                            color: ColorsConst.textDarkBlack,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16.0,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "Uploading ${state.uploadingFiles ? "Files" : "Data"}",
                                        style: const TextStyle(
                                          color: ColorsConst.textGrey2,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const LinearProgressIndicator(
                                    color: ColorsConst.indigo,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      state.rooms.isEmpty
                          ? const NoRoomWidget()
                          : Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16.0,
                                ),
                                itemCount: state.rooms.length,
                                itemBuilder: (context, index) {
                                  return RoomTile(
                                    room: state.rooms[index],
                                    onTileTap: () =>
                                        notifier.goToRoomDetailPage(
                                          roomData: state.rooms[index],
                                          folderAppendedPath:
                                              folderAppendedPath,
                                        ),
                                    // onDeleteTap: () async {
                                    //   await notifier.deleteRoom(
                                    //     state.rooms[index]["mobileroomcode"],
                                    //   );
                                    //   notifier.getRoomsBySchoolID(
                                    //     widget.school["schoolId"],
                                    //     school: widget.school,
                                    //   );
                                    // },
                                    onDeleteTap: () async {
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (context) {
                                          return Dialog(
                                            insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                                            backgroundColor: Colors.transparent,
                                            child: CustomDeleteDialog(
                                              title: "Delete Room",
                                              message: "Are you sure you want to delete this room?",
                                              onDeleteTap: () async {
                                                await notifier.deleteRoom(
                                                  state.rooms[index]["mobileroomcode"],
                                                );
                                                await notifier.getRoomsBySchoolID(
                                                  widget.school["schoolId"],
                                                  school: widget.school,
                                                );

                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(
                                                    content: Text("Room deleted successfully."),
                                                    backgroundColor: ColorsConst.black,
                                                  ),
                                                );
                                              },
                                            ),
                                          );
                                        },
                                      );
                                    },

                                    onEditTap: () => showAddRoomBottomSheet(
                                      room: state.rooms[index],
                                    ),
                                    onUploadTap: () =>
                                        notifier.postCompleteData(
                                          room: state.rooms[index],
                                          schoolData: widget.school,
                                        ),
                                    onShareTap: () =>
                                        notifier.shareCompleteData(
                                          room: state.rooms[index],
                                          schoolData: widget.school,
                                          appendedPath: folderAppendedPath,
                                        ),
                                  );
                                },
                                separatorBuilder: (_, __) => const Divider(
                                  height: 0.0,
                                  color: ColorsConst.borderGrey,
                                ),
                              ),
                            ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: CustomButton(
                          name: "+ Add Class",
                          onTap: showAddRoomBottomSheet,
                        ),
                      ),
                    ],
                  ),
            onRefresh: () async => await notifier.getRoomsBySchoolID(
              widget.school["schoolId"],
              school: widget.school,
            ),
          ),
        ),
      ),
    );
  }
}
