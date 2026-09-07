import 'package:equatable/equatable.dart';

class ReturnClaimRequestModel extends Equatable {
  final String vendorProductId;
  final String itemId;
  final int returnQuantity;
  final String reason;
  final String comments;
  final List<String> images;

  const ReturnClaimRequestModel({
    required this.vendorProductId,
    required this.itemId,
    required this.returnQuantity,
    required this.reason,
    required this.comments,
    required this.images,
  });

  Map<String, dynamic> toJson() {
    return {
      'vendorProductId': vendorProductId,
      'itemId': itemId,
      'returnQuantity': returnQuantity,
      'reason': reason,
      'comments': comments,
      'images': images,
    };
  }

  @override
  List<Object?> get props => [
    vendorProductId,
    itemId,
    returnQuantity,
    reason,
    comments,
    images,
  ];
}
