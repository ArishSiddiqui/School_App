import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class StockModuleState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> raisedIssue;
  final bool refreshing;

  const StockModuleState({
    this.status = ApiStatus.initial,
    this.raisedIssue = const <Map<String, dynamic>>[],
    this.refreshing = false,
  });

  StockModuleState copyWith({
    ApiStatus? status,
    List<Map<String, dynamic>>? raisedIssue,
    bool? refreshing,
  }) {
    return StockModuleState(
      status: status ?? this.status,
      raisedIssue: raisedIssue ?? this.raisedIssue,
      refreshing: refreshing ?? this.refreshing,
    );
  }

  @override
  List<Object?> get props => [status, raisedIssue, refreshing];
}
