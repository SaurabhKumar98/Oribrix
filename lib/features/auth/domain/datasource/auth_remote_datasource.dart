

import 'package:housizy/features/auth/domain/models/login_request_model.dart';
import 'package:housizy/features/auth/domain/models/login_response_model.dart';

abstract class AuthRemoteDatasource {
  Future<LoginResponseModel> login({
    required LoginRequestModel request,
  });
}