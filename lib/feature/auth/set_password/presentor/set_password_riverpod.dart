import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'set_password_repository.dart';
import 'set_password_state.dart';

class SetPasswordStateNotifier extends StateNotifier<SetPasswordState> {
  final SetPasswordRepository repository;
  SetPasswordStateNotifier({required this.repository})
    : super(const SetPasswordState());

  void updateIsCorrectPassword(bool val) {
    state = state.copywith(isCorrectPassword: val);
  }

  void resetPassword({required String password, required String userId}) async {
    state = state.copywith(status: ApiStatus.loading);
    final passwordData = {"newPassword": password, "userid": userId};
    LogManager.traceEvent(gesture, "User initiated password reset flow.");
    final result = await repository.setNewPassword(passwordData);
    result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(status: ApiStatus.success);
        Head.offAll(AppPages.login);
      },
    );
  }
}

final setPasswordProvider =
    StateNotifierProvider<SetPasswordStateNotifier, SetPasswordState>(
      (ref) => sl<SetPasswordStateNotifier>(),
    );
