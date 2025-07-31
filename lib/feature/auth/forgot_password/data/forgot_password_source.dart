import '../../../../config/dio/dio_config.dart';
import '../../../../core/const/app_const.dart';
import '../../../../core/custom/custom.dart';
import '../../../../core/error/exceptions.dart';
import 'model/character_model.dart';
import 'package:dio/dio.dart';

abstract class ForgotPasswordDataSource {
  Future<List<CharacterModel>> fetchCharacters();
}

class ForgotPasswordDataSourceImpl implements ForgotPasswordDataSource {
  final DioClient dioClient;
  ForgotPasswordDataSourceImpl({required this.dioClient});

  @override
  Future<List<CharacterModel>> fetchCharacters() async {
    List<CharacterModel> allCharacters = <CharacterModel>[];
    final response = await dioClient.dio.request(
      '$baseUrl/characters',
      options: Options(method: 'GET'),
    );
    if (response.statusCode == 200) {
      CustomLogger.pP(response.data);
      for (var d in response.data['characters']) {
        final CharacterModel character = CharacterModel.fromJson(d);
        allCharacters.add(character);
      }
      return allCharacters;
    } else {
      throw const ServerException('Failed to get all Characters');
    }
  }
}
