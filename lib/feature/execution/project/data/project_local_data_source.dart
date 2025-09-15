import '../../../../config/local_storage/app_local_prefs.dart';

abstract class ExecutionProjectLocalDataSource {
  List<Map<String, dynamic>> getProjects();
  List<Map<String, dynamic>> getPlans();
  Future<void> createProject({
    required String id,
    required Map<String, dynamic> project,
  });
  Future<void> createPlan({
    required String id,
    required Map<String, dynamic> plan,
  });
  Future<void> createRoom({
    required String id,
    required Map<String, dynamic> room,
  });
  Future<void> createWall({
    required String id,
    required Map<String, dynamic> wall,
  });
  Future<void> createPanel({
    required String id,
    required Map<String, dynamic> panel,
  });
}

class ExecutionProjectLocalDataSourceImpl
    implements ExecutionProjectLocalDataSource {
  final AppLocalPrefs projectDBPref;
  final AppLocalPrefs planDBPref;
  final AppLocalPrefs roomDBPref;
  final AppLocalPrefs wallDBPref;
  final AppLocalPrefs panelDBPref;
  ExecutionProjectLocalDataSourceImpl({
    required this.projectDBPref,
    required this.planDBPref,
    required this.roomDBPref,
    required this.wallDBPref,
    required this.panelDBPref,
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
  Future<void> createProject({
    required String id,
    required Map<String, dynamic> project,
  }) async {
    final data = projectDBPref.read(id);
    if (data == null || data.isEmpty) {
      await projectDBPref.createOrUpdate(id, project);
    }
  }

  @override
  Future<void> createPlan({
    required String id,
    required Map<String, dynamic> plan,
  }) async {
    final data = planDBPref.read(id);
    if (data == null || data.isEmpty) {
      await planDBPref.createOrUpdate(id, plan);
    }
  }

  @override
  Future<void> createPanel({
    required String id,
    required Map<String, dynamic> panel,
  }) async {
    final data = panelDBPref.read(id);
    if (data == null || data.isEmpty) {
      await panelDBPref.createOrUpdate(id, panel);
    }
  }

  @override
  Future<void> createRoom({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    final data = roomDBPref.read(id);
    if (data == null || data.isEmpty) {
      await roomDBPref.createOrUpdate(id, room);
    }
  }

  @override
  Future<void> createWall({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    final data = wallDBPref.read(id);
    if (data == null || data.isEmpty) {
      await wallDBPref.createOrUpdate(id, wall);
    }
  }
}
