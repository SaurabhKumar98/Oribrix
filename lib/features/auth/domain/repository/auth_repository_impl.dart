import 'package:housizy/core/errors/app_exception.dart';
import 'package:housizy/core/errors/result.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/models/login_request_model.dart';
import 'package:housizy/features/auth/domain/models/login_response_model.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;

  AuthRepositoryImpl(this.remoteDatasource);

  @override
  Future<Result<LoginResponseModel>> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await remoteDatasource.login(
        request: LoginRequestModel(phone: phone, password: password),
      );

      return Result.success(response);
    } on AppException catch (e) {
      return Result.failure(e.message);
    } catch (_) {
      return Result.failure('Something went wrong. Please try again.');
    }
  }
}
