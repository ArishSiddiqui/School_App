import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../injection_container.dart';
import 'sign_up_state.dart';

class SignUpStateNotifier extends StateNotifier<SignUpState> {
  SignUpStateNotifier() : super(const SignUpState());

  void signUp() {}
}

final signUpProvider = StateNotifierProvider<SignUpStateNotifier, SignUpState>(
  (ref) => sl<SignUpStateNotifier>(),
);
