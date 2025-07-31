import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../injection_container.dart';
import 'forgot_password_state.dart';

class ForgotPasswordStateNotifier extends StateNotifier<ForgotPasswordState> {
  ForgotPasswordStateNotifier() : super(const ForgotPasswordState());
}

final forgotPasswordProvider =
    StateNotifierProvider<ForgotPasswordStateNotifier, ForgotPasswordState>(
      (ref) => sl<ForgotPasswordStateNotifier>(),
    );
