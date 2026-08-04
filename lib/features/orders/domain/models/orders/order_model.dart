// import 'package:equatable/equatable.dart';

// class OrderModel extends Equatable {
//   final String orderId;
//   final String site;
//   final String amount;
//   final String status;
//   final bool isDelivered;

//   const OrderModel({
//     required this.orderId,
//     required this.site,
//     required this.amount,
//     required this.status,
//     required this.isDelivered,
//   });

//   factory OrderModel.fromJson(Map<String, dynamic> json) {
//     return OrderModel(
//       orderId: json['order_id'] ?? '',
//       site: json['site'] ?? '',
//       amount: json['amount'] ?? '',
//       status: json['status'] ?? '',
//       isDelivered: json['is_delivered'] ?? false,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'order_id': orderId,
//       'site': site,
//       'amount': amount,
//       'status': status,
//       'is_delivered': isDelivered,
//     };
//   }

//   @override
//   List<Object?> get props => [orderId, site, amount, status, isDelivered];
// }
