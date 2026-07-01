import 'package:housizy/features/setup_account/domain/models/setup_account_request_model.dart';

abstract class SetupAccountRepository {
  Future<void> submitSetupAccount(SetupAccountRequestModel request);
}
