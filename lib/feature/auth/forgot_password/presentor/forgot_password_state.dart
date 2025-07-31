import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ForgotPasswordState extends Equatable {
  final bool loading;
  final ApiStatus status;
  const ForgotPasswordState({
    this.loading = false,
    this.status = ApiStatus.initial,
  });

  ForgotPasswordState copywith({bool? loading, ApiStatus? status}) {
    return ForgotPasswordState(
      loading: loading ?? this.loading,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [loading, status];
}
