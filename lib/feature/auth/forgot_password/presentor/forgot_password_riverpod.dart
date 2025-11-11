import 'package:can_image/core/const/app_const.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import 'forgot_password_repository.dart';
import 'forgot_password_state.dart';

class ForgotPasswordStateNotifier extends StateNotifier<ForgotPasswordState> {
  final ForgotPasswordRepository repository;
  ForgotPasswordStateNotifier({required this.repository})
    : super(const ForgotPasswordState());

  Future<void> goToOtp(String mobileNo) async {
    state = state.copywith(status: ApiStatus.loading);
    final forgotData = {"mobileNo": mobileNo};
    LogManager.traceEvent(
      gesture,
      "User initiated OTP send action from the Forgot Password page.",
    );
    final result = await repository.getOtp(forgotData);
    result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(status: ApiStatus.success);
        final VerifyOtpPageData arguments = VerifyOtpPageData(
          mobileNo: mobileNo,
          userID: apiData["data"]["userid"].toString(),
        );
        Head.to(AppPages.verifyOtp, arguments: arguments);
      },
    );
  }
}

final forgotPasswordProvider =
    StateNotifierProvider<ForgotPasswordStateNotifier, ForgotPasswordState>(
      (ref) => sl<ForgotPasswordStateNotifier>(),
    );
