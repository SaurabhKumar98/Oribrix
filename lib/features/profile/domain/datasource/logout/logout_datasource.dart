import 'package:housizy/core/shared/models/general_model.dart';

abstract class LogoutDatasource {
  Future<GeneralModel> logout({required String refreshToken});
}
