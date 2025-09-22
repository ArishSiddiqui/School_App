import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/const/app_const.dart';
import '../../../../core/custom/custom.dart';
import '../presentor/execution_room_riverpod.dart';
import 'widgets/widgets.dart';

class ExecutionRoomPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> school;
  const ExecutionRoomPage({required this.school, super.key});

  @override
  ConsumerState<ExecutionRoomPage> createState() => _ExecutionRoomPageState();
}

class _ExecutionRoomPageState extends ConsumerState<ExecutionRoomPage> {
  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(executionRoomProvider.notifier)
          .getRoomsByRoomIDs(widget.school["roomIDs"]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(executionRoomProvider);
    final notifier = ref.read(executionRoomProvider.notifier);
    return Scaffold(
      appBar: const CustomAppBar(showBackButton: true, title: "Class"),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(gradient: lightIndigoGradient),
          child: state.status == ApiStatus.loading
              ? const CustomLoader()
              : state.rooms.isEmpty
              ? const NoRoomWidget()
              : ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: state.rooms.length,
                  itemBuilder: (context, index) {
                    return RoomTile(
                      room: state.rooms[index],
                      onTileTap: () => notifier.goToRoomDetailPage(
                        roomData: state.rooms[index],
                      ),
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(height: 12.0),
                ),
        ),
      ),
    );
  }
}
