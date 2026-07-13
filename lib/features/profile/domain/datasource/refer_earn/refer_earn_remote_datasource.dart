import 'package:housizy/features/profile/domain/models/refer_earn/refer_earn_model.dart';

abstract class ReferEarnRemoteDatasource {
  Future<ReferEarnModel> getReferEarnData();
}
