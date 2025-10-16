import '../../../../config/local_storage/app_local_prefs.dart';
import '../../../../core/error/exceptions.dart';

abstract class OtherProjectLocalDataSource {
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
  Map<String, dynamic> getPlanByID(String planID);
  // Future<void> createPanel({
  //   required String id,
  //   required Map<String, dynamic> panel,
  // });
  // List<Map<String, dynamic>> getPanelByPanelIds(List<String> ids);
}

class OtherProjectLocalDataSourceImpl implements OtherProjectLocalDataSource {
  final AppLocalPrefs projectDBPref;
  final AppLocalPrefs planDBPref;
  final AppLocalPrefs roomDBPref;
  final AppLocalPrefs wallDBPref;
  // final AppLocalPrefs panelDBPref;
  OtherProjectLocalDataSourceImpl({
    required this.projectDBPref,
    required this.planDBPref,
    required this.roomDBPref,
    required this.wallDBPref,
    // required this.panelDBPref,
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
    Map<String, dynamic> data = projectDBPref.read(id) ?? {};
    data.addAll(project);
    await projectDBPref.createOrUpdate(id, data);
  }

  @override
  Future<void> createPlan({
    required String id,
    required Map<String, dynamic> plan,
  }) async {
    Map<String, dynamic> data = planDBPref.read(id) ?? {};
    data.addAll(plan);
    await planDBPref.createOrUpdate(id, data);
  }

  @override
  Future<void> createRoom({
    required String id,
    required Map<String, dynamic> room,
  }) async {
    Map<String, dynamic> data = roomDBPref.read(id) ?? {};
    data.addAll(room);
    await roomDBPref.createOrUpdate(id, data);
  }

  @override
  Future<void> createWall({
    required String id,
    required Map<String, dynamic> wall,
  }) async {
    Map<String, dynamic> data = wallDBPref.read(id) ?? {};
    data.addAll(wall);
    await wallDBPref.createOrUpdate(id, data);
  }

  // @override
  // Future<void> createPanel({
  //   required String id,
  //   required Map<String, dynamic> panel,
  // }) async {
  //   Map<String, dynamic> data = panelDBPref.read(id) ?? {};
  //   data.addAll(panel);
  //   await panelDBPref.createOrUpdate(id, data);
  // }

  // @override
  // List<Map<String, dynamic>> getPanelByPanelIds(List<String> ids) {
  //   List<Map<String, dynamic>> allObjects = [];
  //   for (String id in ids) {
  //     final Map<String, dynamic> object = panelDBPref.read(id) ?? {};
  //     allObjects.add(object);
  //   }
  //   return allObjects;
  // }

  @override
  Map<String, dynamic> getPlanByID(String planID) {
    final Map<String, dynamic>? plan = planDBPref.read(planID);
    if (plan != null) {
      return plan;
    } else {
      throw LocalDBException("Failed to find plan with id: $planID");
    }
  }
}
