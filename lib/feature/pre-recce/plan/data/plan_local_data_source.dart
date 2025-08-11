import '../../../../config/local_storage/app_local_prefs.dart';

abstract class PlanLocalDataSource {
  List<Map<String, dynamic>> getPlans();
}

class PlanLocalDataSourceImpl implements PlanLocalDataSource {
  final AppLocalPrefs planDBPref;
  PlanLocalDataSourceImpl({required this.planDBPref});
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
}
