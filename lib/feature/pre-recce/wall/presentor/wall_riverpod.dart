import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'wall_repository.dart';
import 'wall_state.dart';

class WallStateNotifier extends StateNotifier<WallState> {
  final WallRepository repository;
  WallStateNotifier({required this.repository}) : super(const WallState());

  Future<void> loadPlansByProjectID({required int projectID}) async {
    // state = state.copywith(status: ApiStatus.loading);
    // final localResult = repository.getLocalPlans();
    // localResult.fold(
    //   (failure) {
    //     state = state.copywith(status: ApiStatus.error);
    //     showCustomSnackBar(message: failure.message ?? 'An error occurred');
    //   },
    //   (apiData) {
    //     final List<Map<String, dynamic>> plansByID = apiData
    //         .where((p) => p["projectId"] == projectID)
    //         .toList();
    //     state = state.copywith(status: ApiStatus.success, plans: plansByID);
    //   },
    // );
  }

  void calculateArea({String? height, String? width}) {
    if (height == null || width == null || height.isEmpty || width.isEmpty) {
      state = state.copywith(area: 0.0);
      return;
    }
    final double dHeight = double.parse(height);
    final double dWidth = double.parse(width);
    final double area = (dHeight * dWidth) / 144;
    state = state.copywith(area: area, height: dHeight, width: dWidth);
  }

  void updateIsExecutable(bool? value) {
    state = state.copywith(isExecutable: value);
  }

  void goToAddObjectPage() {
    final double? area = state.area;
    if (area == null || area <= 0.0) {
      showCustomSnackBar(
        message: 'Please enter a valid height and width for the wall.',
      );
      return;
    }
    Head.to(AppPages.addWallObject);
  }
}

final wallProvider = StateNotifierProvider<WallStateNotifier, WallState>(
  (ref) => sl<WallStateNotifier>(),
);
