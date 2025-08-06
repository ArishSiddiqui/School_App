import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'project_repository.dart';
import 'project_state.dart';

class ProjectStateNotifier extends StateNotifier<ProjectState> {
  final ProjectRepository repository;
  ProjectStateNotifier({required this.repository}) : super(const ProjectState());

  Future<void> login({required String cred, required String password}) async {
    state = state.copywith(status: ApiStatus.loading);
    final loginData = {
      "loginid": cred,
      "password": password,
      "uid": AppConst.deviceID,
    };
    final result = await repository.login(loginData);
    result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(status: ApiStatus.success);
      },
    );
  }
}

final projectProvider = StateNotifierProvider<ProjectStateNotifier, ProjectState>(
  (ref) => sl<ProjectStateNotifier>(),
);
