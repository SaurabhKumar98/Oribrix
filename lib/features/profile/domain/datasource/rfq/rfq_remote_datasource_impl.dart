import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';

class RfqRemoteDatasourceImpl implements RfqRemoteDatasource {
  @override
  Future<void> sendRfq() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
