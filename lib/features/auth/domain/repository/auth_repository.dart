import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/auth/domain/models/login_response_model.dart';

abstract class AuthRepository {
  Future<Result<LoginResponseModel>>
      login({
    required String phone,
    required String password,
  });
}