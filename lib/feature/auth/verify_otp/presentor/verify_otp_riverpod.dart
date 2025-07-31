import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../injection_container.dart';
import 'verify_otp_state.dart';

class VerfiyOtpStateNotifier extends StateNotifier<VerfiyOtpState> {
  VerfiyOtpStateNotifier() : super(const VerfiyOtpState());
}

final verfiyOtpProvider =
    StateNotifierProvider<VerfiyOtpStateNotifier, VerfiyOtpState>(
      (ref) => sl<VerfiyOtpStateNotifier>(),
    );
