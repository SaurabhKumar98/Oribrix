import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/orders/domain/datasource/reorder_history/reorder_history_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/orders/orders_response_model.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';

class ReorderHistoryRepositoryImpl implements ReorderHistoryRepository {
  final ReorderHistoryRemoteDatasource remoteDatasource;
  ReorderHistoryRepositoryImpl(this.remoteDatasource);
  @override
  Future<OrdersResponseModel> getReorderHistory({
    required String status,
    required int page,
  }) async {
    return await remoteDatasource.getReorderHistory(status: status, page: page);
  }

  @override
  Future<GeneralModel> reOrder({required String orderId}) async {
    return await remoteDatasource.reOrder(orderId: orderId);
  }
}
