import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class ExecutionProjectState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> projects;
  final List<Map<String, dynamic>> plans;
  final String? selectedProjectName;
  const ExecutionProjectState({
    this.status = ApiStatus.initial,
    this.projects = const <Map<String, dynamic>>[],
    this.plans = const <Map<String, dynamic>>[],
    this.selectedProjectName,
  });

  ExecutionProjectState copywith({
    List<Map<String, dynamic>>? projects,
    List<Map<String, dynamic>>? plans,
    ApiStatus? status,
    String? selectedProjectName,
  }) {
    return ExecutionProjectState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      plans: plans ?? this.plans,
      selectedProjectName: selectedProjectName ?? this.selectedProjectName,
    );
  }

  @override
  List<Object?> get props => [status, projects, plans, selectedProjectName];
}
