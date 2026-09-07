import 'package:housizy/features/profile/domain/models/refer_earn/referral_response_model.dart';

abstract class ReferEarnRemoteDatasource {
  Future<ReferralResponseModel> getReferEarnData();
}
