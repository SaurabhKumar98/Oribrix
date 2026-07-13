import 'package:housizy/features/orders/domain/datasource/reorder_history/reorder_history_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/reorder_history/reorder_order_model.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';

class ReorderHistoryRepositoryImpl implements ReorderHistoryRepository {
  final ReorderHistoryRemoteDatasource remoteDatasource;
  ReorderHistoryRepositoryImpl(this.remoteDatasource);
  @override
  Future<List<ReorderOrderModel>> getReorderHistory() async {
    return await remoteDatasource.getReorderHistory();
  }
}
