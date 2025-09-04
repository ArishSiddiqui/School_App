import '../../../../config/local_storage/app_local_prefs.dart';

abstract class HomeLocalDataSource {
  Future<void> storeMasterData({
    required String id,
    required List<Map<String, dynamic>> data,
  });
  List<Map<String, dynamic>> getMasterData(String id);
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final AppLocalPrefs masterDBPref;
  HomeLocalDataSourceImpl({required this.masterDBPref});

  @override
  Future<void> storeMasterData({
    required String id,
    required List<Map<String, dynamic>> data,
  }) async {
    await masterDBPref.createOrUpdateWithType<List<Map<String, dynamic>>>(
      id,
      data,
    );
  }

  @override
  List<Map<String, dynamic>> getMasterData(String id) {
    return ((masterDBPref.readWithType(id) ?? []) as List)
        .map((d) => Map<String, dynamic>.from(d))
        .toList();
  }
}
