import 'package:housizy/features/setup_account/domain/datasource/setup_account_remote_datasource.dart';
import 'package:housizy/features/setup_account/domain/models/setup_account_request_model.dart';
import 'package:housizy/features/setup_account/domain/repository/setup_account_repository.dart';

class SetupAccountRepositoryImpl implements SetupAccountRepository {
  final SetupAccountRemoteDatasource remoteDatasource;

  SetupAccountRepositoryImpl(this.remoteDatasource);

  @override
  Future<void> submitSetupAccount(SetupAccountRequestModel request) {
    return remoteDatasource.submitSetupAccount(request);
  }
}
