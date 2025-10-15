import 'package:equatable/equatable.dart';

import '../../../../core/const/app_const.dart';

class OtherProjectState extends Equatable {
  final ApiStatus status;
  final List<Map<String, dynamic>> projects;
  final List<Map<String, dynamic>> plans;
  final String? selectedProjectName;
  final bool isSearchingPlans;
  final List<Map<String, dynamic>> searchedPlans;
  const OtherProjectState({
    this.status = ApiStatus.initial,
    this.projects = const <Map<String, dynamic>>[],
    this.plans = const <Map<String, dynamic>>[],
    this.searchedPlans = const <Map<String, dynamic>>[],
    this.isSearchingPlans = false,
    this.selectedProjectName,
  });

  OtherProjectState copywith({
    List<Map<String, dynamic>>? projects,
    List<Map<String, dynamic>>? plans,
    List<Map<String, dynamic>>? searchedPlans,
    bool? isSearchingPlans,
    ApiStatus? status,
    String? selectedProjectName,
  }) {
    return OtherProjectState(
      status: status ?? this.status,
      projects: projects ?? this.projects,
      plans: plans ?? this.plans,
      searchedPlans: searchedPlans ?? this.searchedPlans,
      isSearchingPlans: isSearchingPlans ?? this.isSearchingPlans,
      selectedProjectName: selectedProjectName ?? this.selectedProjectName,
    );
  }

  @override
  List<Object?> get props => [
    status,
    projects,
    plans,
    selectedProjectName,
    searchedPlans,
    isSearchingPlans,
  ];
}
