import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/navigation/navigator.dart';
import '../../../../injection_container.dart';
import 'set_password_state.dart';

class SetPasswordStateNotifier extends StateNotifier<SetPasswordState> {
  SetPasswordStateNotifier() : super(const SetPasswordState());

  void updateIsCorrectPassword(bool val) {
    state = state.copywith(isCorrectPassword: val);
  }

  void resetPassword() {
    Head.offAll(AppPages.login);
  }
}

final setPasswordProvider =
    StateNotifierProvider<SetPasswordStateNotifier, SetPasswordState>(
      (ref) => sl<SetPasswordStateNotifier>(),
    );
