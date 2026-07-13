class ReorderOrderModel {
  final String orderId;
  final String status;
  final String date;
  final String items;
  final String amount;
  final bool isActive;
  const ReorderOrderModel({
    required this.orderId,
    required this.status,
    required this.date,
    required this.items,
    required this.amount,
    required this.isActive,
  });
}
