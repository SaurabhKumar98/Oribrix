import 'package:housizy/features/profile/domain/datasource/refer_earn/refer_earn_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository.dart';

class ReferEarnRepositoryImpl implements ReferEarnRepository {
  final ReferEarnRemoteDatasource remoteDatasource;

  ReferEarnRepositoryImpl(this.remoteDatasource);

  @override
  Future<ReferralResponseModel> getReferEarnData() {
    return remoteDatasource.getReferEarnData();
  }
}
