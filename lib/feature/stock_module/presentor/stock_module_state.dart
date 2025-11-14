import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class StockModuleState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> allInvetory;
  final List<Map<String, dynamic>> inventoryDetail;
  final bool refreshing;

  const StockModuleState({
    this.status = ApiStatus.initial,
    this.allInvetory = const <Map<String, dynamic>>[],
    this.inventoryDetail = const <Map<String, dynamic>>[],
    this.refreshing = false,
  });

  StockModuleState copyWith({
    ApiStatus? status,
    List<Map<String, dynamic>>? allInvetory,
    List<Map<String, dynamic>>? inventoryDetail,
    bool? refreshing,
  }) {
    return StockModuleState(
      status: status ?? this.status,
      allInvetory: allInvetory ?? this.allInvetory,
      inventoryDetail: inventoryDetail ?? this.inventoryDetail,
      refreshing: refreshing ?? this.refreshing,
    );
  }

  @override
  List<Object?> get props => [status, allInvetory, inventoryDetail, refreshing];
}
