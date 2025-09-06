import 'package:can_image/core/custom/custom_addbutton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/const/asset_const.dart';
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
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(roomProvider.notifier)
          .getRoomsBySchoolID(widget.school["schoolId"]),
    );
  }

  Future<T?> showAddRoomBottomSheet<T>({Map<String, dynamic>? room}) {
    return showModalBottomSheet(
      backgroundColor: ColorsConst.white,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: screenHeight! * 0.8),
      isDismissible: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(24.0),
      ),
      context: context,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AddRoomForm(schoolID: widget.school["schoolId"], room: room),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(roomProvider);
    final notifier = ref.read(roomProvider.notifier);
    // return Scaffold(
    //   floatingActionButton: FloatingActionButton.extended(
    //     onPressed: showAddRoomBottomSheet,
    //     backgroundColor: ColorsConst.primary,
    //     foregroundColor: ColorsConst.white,
    //     icon: const Icon(Icons.add_rounded),
    //     label: const Text(
    //       "Add Room",
    //       style: TextStyle(fontWeight: FontWeight.w600),
    //     ),
    //   ),
    //
    //   appBar: const CustomAppBar(showBackButton: true),
    //   body: SafeArea(
    //     child: state.status == ApiStatus.loading
    //         ? const CustomLoader()
    //         : state.rooms.isEmpty
    //         ? Center(
    //       child: Padding(
    //         padding: const EdgeInsets.all(15.0),
    //         child: Column(
    //           mainAxisAlignment: MainAxisAlignment.center,
    //           children: [
    //             const SizedBox(height: 24),
    //             const Text(
    //               "No rooms Found.",
    //               style: TextStyle(
    //                 fontSize: 25,
    //                 fontWeight: FontWeight.bold,
    //                 color: Colors.black87,
    //               ),
    //               textAlign: TextAlign.center,
    //             ),
    //             const SizedBox(height: 8),
    //             const Text(
    //               "Please add a room to continue",
    //               style: TextStyle(
    //                 fontSize: 20,
    //                 color: ColorsConst.violet,
    //               ),
    //               textAlign: TextAlign.center,
    //             ),
    //             Image.asset(
    //               AssetImages.room,
    //               width: 300,
    //               height: 300,
    //             ),
    //
    //           ],
    //         ),
    //       ),
    //     )
    //         : ListView.separated(
    //             padding: const EdgeInsets.symmetric(vertical: 16.0),
    //             itemCount: state.rooms.length,
    //             itemBuilder: (context, index) {
    //               return RoomTile(
    //                 name:
    //                     "${state.rooms[index]["roomtype"]} - ${state.rooms[index]["roomname"]}",
    //                 onTileTap: () => notifier.goToRoomDetailPage(
    //                   roomData: state.rooms[index],
    //                 ),
    //                 onDeleteTap: () async {
    //                   await notifier.deleteRoom(
    //                     state.rooms[index]["mobileroomcode"],
    //                   );
    //                   notifier.getRoomsBySchoolID(widget.school["schoolId"]);
    //                 },
    //                 onEditTap: () =>
    //                     showAddRoomBottomSheet(room: state.rooms[index]),
    //                 onUploadTap: () => notifier.postCompleteData(
    //                   roomID: state.rooms[index]["mobileroomcode"],
    //                   schoolData: widget.school,
    //                 ),
    //               );
    //             },
    //             separatorBuilder: (_, __) =>
    //                 const Divider(height: 0.0, color: ColorsConst.borderGrey),
    //           ),
    //   ),
    // );
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true),
      body: SafeArea(
        child: state.status == ApiStatus.loading
            ? const CustomLoader()
            : state.rooms.isEmpty
            ? Center(
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 24),
                const Text(
                  "No rooms Found.",
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  "Please add a room to continue",
                  style: TextStyle(
                    fontSize: 20,
                    color: ColorsConst.violet,
                  ),
                  textAlign: TextAlign.center,
                ),
                Image.asset(
                  AssetImages.room,
                  width: 300,
                  height: 300,
                ),
              ],
            ),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          itemCount: state.rooms.length,
          itemBuilder: (context, index) {
            return RoomTile(
              name:
              "${state.rooms[index]["roomtype"]} - ${state.rooms[index]["roomname"]}",
              onTileTap: () => notifier.goToRoomDetailPage(
                roomData: state.rooms[index],
              ),
              onDeleteTap: () async {
                await notifier.deleteRoom(
                  state.rooms[index]["mobileroomcode"],
                );
                notifier.getRoomsBySchoolID(widget.school["schoolId"]);
              },
              onEditTap: () =>
                  showAddRoomBottomSheet(room: state.rooms[index]),
              onUploadTap: () => notifier.postCompleteData(
                roomID: state.rooms[index]["mobileroomcode"],
                schoolData: widget.school,
              ),
            );
          },
          separatorBuilder: (_, __) =>
          const Divider(height: 0.0, color: ColorsConst.borderGrey),
        ),
      ),


      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(25.8),
        child: customaddbutton(
          text: "+ Add Class",
          onPressed: () => showAddRoomBottomSheet(),
        ),
      ),

    );

  }
}
