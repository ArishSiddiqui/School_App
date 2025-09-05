import 'package:can_image/core/extensions/custom_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../config/navigation/navigator.dart';
import '../../../../../core/const/app_const.dart';
import '../../../../../core/const/color_const.dart';
import '../../../../../core/custom/custom.dart';
import '../../presentor/room_riverpod.dart';

class AddRoomForm extends StatefulWidget {
  final int schoolID;
  final Map<String, dynamic>? room;
  const AddRoomForm({required this.schoolID, this.room, super.key});

  @override
  State<AddRoomForm> createState() => _AddRoomFormState();
}

class _AddRoomFormState extends State<AddRoomForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ValueNotifier<String?> _roomTypeNotifier = ValueNotifier<String?>(null);
  final TextEditingController floorController = TextEditingController();
  final TextEditingController roomNameController = TextEditingController();
  Map<String, dynamic> roomTypeData = {};
  final TextEditingController wallNumberController = TextEditingController(
    text: "4",
  );

  @override
  void initState() {
    super.initState();
    initialize();
  }

  void initialize() {
    if (widget.room != null) {
      roomTypeData = Map<String, dynamic>.from(widget.room?["roomtype"] ?? {});
      _roomTypeNotifier.value = roomTypeData["name"];
      floorController.text = widget.room?["floor"].toString() ?? "";
      roomNameController.text = widget.room?["roomname"];
      wallNumberController.text = widget.room?["noofwalls"].toString() ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final state = ref.watch(roomProvider);
        final notifier = ref.read(roomProvider.notifier);
        return state.status == ApiStatus.loading
            ? const CustomLoader()
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: ColorsConst.primary,
                          ),
                          onPressed: () async {
                            if (_formKey.currentState?.validate() ?? false) {
                              final String roomID =
                                  widget.room != null &&
                                      widget.room?["mobileroomcode"] != null &&
                                      widget.room?["mobileroomcode"].isNotEmpty
                                  ? widget.room!["mobileroomcode"]
                                  : "RM_${DateTime.now().toUniqueID()}";
                              final int difference = widget.room == null
                                  ? int.parse(wallNumberController.text)
                                  : int.parse(wallNumberController.text) -
                                        (widget.room?["wallIDs"] as List)
                                            .length;
                              final List<String> newWallIDs = difference == 0
                                  ? (widget.room?["wallIDs"] as List<String>? ??
                                        <String>[])
                                  : await notifier.createWalls(
                                      roomID: roomID,
                                      wallNo: difference,
                                      addedWallNos:
                                          (widget.room?["wallIDs"]
                                                      as List<String>? ??
                                                  <String>[])
                                              .length,
                                    );
                              List<String> wallIDs =
                                  widget.room?["wallIDs"] as List<String>? ??
                                  <String>[];
                              if (difference > 0) {
                                for (String id in newWallIDs) {
                                  wallIDs.add(id);
                                }
                              }
                              final Map<String, dynamic> roomData = {
                                "mobileroomcode": roomID,
                                "floor": int.parse(floorController.text),
                                "roomtype": roomTypeData,
                                "roomname": roomNameController.text,
                                "noofwalls": int.parse(
                                  wallNumberController.text,
                                ),
                                "schoolID": widget.schoolID,
                                "roomvideo": widget.room?["roomvideo"],
                                "roomvideoThumbnail":
                                    widget.room?["roomvideoThumbnail"] ?? "",
                                "totalArea": widget.room?["totalArea"],
                                "uploadedAt": widget.room?["uploadedAt"],
                                "serverUrl": widget.room?["serverUrl"],
                                "isSynced": widget.room?["isSynced"] ?? false,
                                "syncedAt": widget.room?["syncedAt"],
                                "wallIDs": wallIDs,
                              };
                              await notifier.storeRoom(
                                id: roomID,
                                room: roomData,
                                isUpdating: widget.room != null,
                              );
                              notifier.getRoomsBySchoolID(widget.schoolID);
                            }
                          },
                          child: Text(
                            widget.room != null ? "Update" : "Save",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Head.back(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: ColorsConst.iconGrey,
                            size: 22.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.all(16.0),
                        children: [
                          CustomTextField(
                            controller: floorController,
                            keyboardType: TextInputType.number,
                            inputFormatter: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              }
                              return null;
                            },
                            label: "Floor",
                          ),
                          const SizedBox(height: 16.0),
                          ValueListenableBuilder(
                            valueListenable: _roomTypeNotifier,
                            builder: (context, val, _) {
                              return CustomDropDownFormField(
                                value: val,
                                label: "Room Type",
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return "Required";
                                  }
                                  return null;
                                },
                                items: roomTypes
                                    .map<DropdownMenuItem<String>>(
                                      (Map<String, dynamic> r) =>
                                          DropdownMenuItem(
                                            value: r["name"],
                                            child: Text(r["name"]),
                                          ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  _roomTypeNotifier.value = v;
                                  roomTypeData = roomTypes.firstWhere(
                                    (r) => r["name"] == v,
                                    orElse: () => {},
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 16.0),
                          CustomTextField(
                            controller: roomNameController,
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              }
                              return null;
                            },
                            label: "Room Name",
                          ),
                          const SizedBox(height: 16.0),
                          CustomTextField(
                            controller: wallNumberController,
                            keyboardType: TextInputType.number,
                            inputFormatter: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return "Required";
                              } else if (int.parse(val) <= 0) {
                                return "Number should be greater then 0";
                              } else if (widget.room != null &&
                                  widget.room?["noofwalls"] > int.parse(val)) {
                                return "The number of walls cannot be less than the previously entered value";
                              }
                              return null;
                            },
                            label: "Number of Walls",
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
      },
    );
  }
}
