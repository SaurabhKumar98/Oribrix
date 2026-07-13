import 'package:housizy/features/orders/domain/models/reorder_history/reorder_order_model.dart';

abstract class ReorderHistoryRemoteDatasource {
  Future<List<ReorderOrderModel>> getReorderHistory();
}
