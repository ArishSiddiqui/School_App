import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'plan_repository.dart';
import 'plan_state.dart';

class PlanStateNotifier extends StateNotifier<PlanState> {
  final PlanRepository repository;
  PlanStateNotifier({required this.repository}) : super(const PlanState());

  void goToRoomPage({required int schoolID, required String schoolName}) {
    Head.to(
      AppPages.preRecceRoom,
      arguments: PreRecceRoomPageData(
        schoolID: schoolID,
        schoolName: schoolName,
      ),
    );
  }

  Future<void> loadPlansByProjectID({required int projectID}) async {
    state = state.copywith(status: ApiStatus.loading);
    final localResult = repository.getLocalPlans();
    localResult.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        final List<Map<String, dynamic>> plansByID = apiData
            .where((p) => p["projectId"] == projectID)
            .toList();
        state = state.copywith(status: ApiStatus.success, plans: plansByID);
      },
    );
  }
}

final planProvider = StateNotifierProvider<PlanStateNotifier, PlanState>(
  (ref) => sl<PlanStateNotifier>(),
);
