import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';

class RfqRepositoryImpl implements RfqRepository {
  final RfqRemoteDatasource datasource;

  RfqRepositoryImpl(this.datasource);

  @override
  Future<void> sendRfq() {
    return datasource.sendRfq();
  }
}
