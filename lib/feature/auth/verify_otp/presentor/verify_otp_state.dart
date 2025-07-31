import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class VerfiyOtpState extends Equatable {
  final bool loading;
  final ApiStatus status;
  const VerfiyOtpState({this.loading = false, this.status = ApiStatus.initial});

  VerfiyOtpState copywith({bool? loading, ApiStatus? status}) {
    return VerfiyOtpState(
      loading: loading ?? this.loading,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [loading, status];
}
