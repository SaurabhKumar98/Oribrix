import 'package:housizy/features/home/domain/models/reorder_history/reorder_order_model.dart';

abstract class ReorderHistoryRemoteDatasource {
  Future<List<ReorderOrderModel>> getReorderHistory();
}
