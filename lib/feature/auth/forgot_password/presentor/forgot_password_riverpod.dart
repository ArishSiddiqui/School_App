import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../injection_container.dart';
import 'forgot_password_state.dart';

class ForgotPasswordStateNotifier extends StateNotifier<ForgotPasswordState> {
  ForgotPasswordStateNotifier() : super(const ForgotPasswordState());

  void goToOtp(String mobileNo) {
    Head.to(AppPages.verifyOtp, arguments: mobileNo);
  }
}

final forgotPasswordProvider =
    StateNotifierProvider<ForgotPasswordStateNotifier, ForgotPasswordState>(
      (ref) => sl<ForgotPasswordStateNotifier>(),
    );
