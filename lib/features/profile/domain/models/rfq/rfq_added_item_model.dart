import 'package:equatable/equatable.dart';

class RfqAddedItem extends Equatable {
  final String productId;
  final String productName;
  final int quantity;
  final String image;
  final String unit;
  final double realPrice;
  final double mrp;

  const RfqAddedItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.image,
    required this.unit,
    this.realPrice = 0,
    this.mrp = 0,
  });

  @override
  List<Object?> get props => [
    productId,
    productName,
    quantity,
    image,
    unit,
    realPrice,
    mrp,
  ];
}
