import 'dart:developer';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/setup_account/domain/datasource/setup_account_remote_datasource.dart';
import 'package:housizy/features/setup_account/domain/models/setup_account_request_model.dart';

class SetupAccountRemoteDatasourceImpl implements SetupAccountRemoteDatasource {
  final ApiClient apiClient;
  SetupAccountRemoteDatasourceImpl(this.apiClient);
  @override
  Future<void> submitSetupAccount(SetupAccountRequestModel request) async {
    await Future.delayed(const Duration(seconds: 1));

    log(request.toJson().toString());
  }
}
