import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class PlanState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> plans;
  const PlanState({
    this.status = ApiStatus.initial,
    this.plans = const <Map<String, dynamic>>[],
  });

  PlanState copywith({List<Map<String, dynamic>>? plans, ApiStatus? status}) {
    return PlanState(status: status ?? this.status, plans: plans ?? this.plans);
  }

  @override
  List<Object?> get props => [status, plans];
}
