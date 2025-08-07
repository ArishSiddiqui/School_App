import '../../../../config/local_storage/app_local_prefs.dart';

abstract class ProjectLocalDataSource {
  List<Map<String, dynamic>> getProjects();
  List<Map<String, dynamic>> getPlans();
  Future<void> storeProject({
    required String id,
    required Map<String, dynamic> project,
  });
  Future<void> storePlan({
    required String id,
    required Map<String, dynamic> plan,
  });
}

class ProjectLocalDataSourceImpl implements ProjectLocalDataSource {
  final AppLocalPrefs projectDBPref;
  final AppLocalPrefs planDBPref;
  ProjectLocalDataSourceImpl({
    required this.projectDBPref,
    required this.planDBPref,
  });
  @override
  List<Map<String, dynamic>> getPlans() {
    List<Map<String, dynamic>> allPlans = [];
    final data = planDBPref.readAll();
    if (data.isNotEmpty) {
      allPlans = data.entries.map((e) {
        return Map<String, dynamic>.from(e.value);
      }).toList();
    }
    return allPlans;
  }

  @override
  List<Map<String, dynamic>> getProjects() {
    List<Map<String, dynamic>> allProjects = [];
    final data = projectDBPref.readAll();
    if (data.isNotEmpty) {
      allProjects = data.entries.map((e) {
        return Map<String, dynamic>.from(e.value);
      }).toList();
    }
    return allProjects;
  }

  @override
  Future<void> storeProject({
    required String id,
    required Map<String, dynamic> project,
  }) async {
    final data = projectDBPref.read(id);
    if (data == null || data.isEmpty) {
      await projectDBPref.createOrUpdate(id, project);
    }
  }

  @override
  Future<void> storePlan({
    required String id,
    required Map<String, dynamic> plan,
  }) async {
    final data = projectDBPref.read(id);
    if (data == null || data.isEmpty) {
      await planDBPref.createOrUpdate(id, plan);
    }
  }
}
