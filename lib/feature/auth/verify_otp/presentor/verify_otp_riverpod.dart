import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/logManager/log_manager.dart';
import '../../../../core/utils/custom_utils.dart';
import '../../../../injection_container.dart';
import '../../forgot_password/presentor/forgot_password_repository.dart';
import 'verify_otp_repository.dart';
import 'verify_otp_state.dart';

class VerfiyOtpStateNotifier extends StateNotifier<VerfiyOtpState> {
  final VerfiyOtpRepository repository;
  final ForgotPasswordRepository forgotRepository;
  VerfiyOtpStateNotifier({
    required this.repository,
    required this.forgotRepository,
  }) : super(const VerfiyOtpState());

  Timer? _timer;

  void _startTimer() {
    _timer?.cancel();
    state = state.copywith(showTimer: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.seconds > 0) {
        int second = state.seconds;
        state = state.copywith(seconds: second - 1);
      } else {
        state = state.copywith(seconds: 60, showTimer: false);
        _timer?.cancel();
      }
    });
  }

  Future<void> resendOtp(String mobileNo) async {
    state = state.copywith(status: ApiStatus.loading);
    final forgotData = {"mobileNo": mobileNo};
    LogManager.traceEvent(
      gesture,
      "User initiated resend OTP action from the Verify Otp page.",
    );
    final result = await forgotRepository.getOtp(forgotData);
    result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        _startTimer();
      },
    );
  }

  void udateCanVerify(bool val) {
    state = state.copywith(canVerify: val);
  }

  Future<void> goToResetPassword({
    required String otp,
    required String userId,
  }) async {
    state = state.copywith(status: ApiStatus.loading);
    final result = await repository.verifyOtp(otp);
    result.fold(
      (failure) {
        state = state.copywith(status: ApiStatus.error);
        showCustomSnackBar(message: failure.message ?? 'An error occurred');
      },
      (apiData) {
        state = state.copywith(status: ApiStatus.success);
        Head.to(AppPages.setPassword, arguments: userId);
      },
    );
  }
}

final verfiyOtpProvider =
    StateNotifierProvider<VerfiyOtpStateNotifier, VerfiyOtpState>(
      (ref) => sl<VerfiyOtpStateNotifier>(),
    );
