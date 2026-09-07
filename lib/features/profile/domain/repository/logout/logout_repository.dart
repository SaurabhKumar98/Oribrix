import 'package:housizy/core/shared/models/general_model.dart';

abstract class LogoutRepository {
  Future<GeneralModel> logout({required String refreshToken});
}
