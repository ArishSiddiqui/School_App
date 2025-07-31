import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class VerfiyOtpState extends Equatable {
  final bool canVerify;
  final bool showTimer;
  final ApiStatus status;
  final int seconds;
  const VerfiyOtpState({
    this.canVerify = false,
    this.showTimer = false,
    this.status = ApiStatus.initial,
    this.seconds = 60,
  });

  VerfiyOtpState copywith({
    bool? canVerify,
    bool? showTimer,
    ApiStatus? status,
    int? seconds,
  }) {
    return VerfiyOtpState(
      canVerify: canVerify ?? this.canVerify,
      showTimer: showTimer ?? this.showTimer,
      status: status ?? this.status,
      seconds: seconds ?? this.seconds,
    );
  }

  @override
  List<Object?> get props => [canVerify, showTimer, status, seconds];
}
