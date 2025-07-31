import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../injection_container.dart';
import 'set_password_state.dart';

class SetPasswordStateNotifier extends StateNotifier<SetPasswordState> {
  SetPasswordStateNotifier() : super(const SetPasswordState());
}

final setPasswordProvider =
    StateNotifierProvider<SetPasswordStateNotifier, SetPasswordState>(
      (ref) => sl<SetPasswordStateNotifier>(),
    );
