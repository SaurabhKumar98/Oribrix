import 'package:equatable/equatable.dart';

class RfqAddedItem extends Equatable {
  final String productId;
  final String productName;
  final int quantity;
  final String image;

  const RfqAddedItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.image,
  });

  @override
  List<Object?> get props => [productId, productName, quantity, image];
}
