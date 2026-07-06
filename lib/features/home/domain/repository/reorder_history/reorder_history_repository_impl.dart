import 'package:housizy/features/home/domain/datasource/reorder_history/reorder_history_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/reorder_history/reorder_order_model.dart';
import 'package:housizy/features/home/domain/repository/reorder_history/reorder_history_repository.dart';

class ReorderHistoryRepositoryImpl implements ReorderHistoryRepository {
  final ReorderHistoryRemoteDatasource remoteDatasource;
  ReorderHistoryRepositoryImpl(this.remoteDatasource);
  @override
  Future<List<ReorderOrderModel>> getReorderHistory() async {
    return await remoteDatasource.getReorderHistory();
  }
}
