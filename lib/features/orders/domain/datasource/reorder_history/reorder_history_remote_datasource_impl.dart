import 'package:housizy/features/orders/domain/datasource/reorder_history/reorder_history_remote_datasource.dart';
import 'package:housizy/features/orders/domain/models/reorder_history/reorder_order_model.dart';

class ReorderHistoryRemoteDatasourceImpl
    implements ReorderHistoryRemoteDatasource {
  @override
  Future<List<ReorderOrderModel>> getReorderHistory() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const [
      ReorderOrderModel(
        orderId: "HZ-88421",
        status: "Active",
        date: "Today · 10:12 AM · Site B-12",
        items: "UltraTech PPC × 100 · TMT 12mm × 1MT",
        amount: "₹46,551",
        isActive: true,
      ),
      ReorderOrderModel(
        orderId: "HZ-88418",
        status: "Delivered",
        date: "12 Nov · 4:30 PM · Site A-04",
        items: "Red Bricks × 2000 · M-Sand × 4T",
        amount: "₹12,200",
        isActive: false,
      ),
      ReorderOrderModel(
        orderId: "HZ-88402",
        status: "Delivered",
        date: "08 Nov · 11:05 AM · Site B-12",
        items: "JSW Neosteel × 15MT · Cement × 60",
        amount: "₹88,900",
        isActive: false,
      ),
      ReorderOrderModel(
        orderId: "HZ-88376",
        status: "Delivered",
        date: "01 Nov · 9:20 AM · Site B-12",
        items: "Asian Apex × 4 cans · Tiles × 200 sqft",
        amount: "₹24,300",
        isActive: false,
      ),
    ];
  }
}
