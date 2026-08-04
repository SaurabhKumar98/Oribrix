class UpdateCartRequestModel {
  final String productId;
  final int quantity;

  const UpdateCartRequestModel({
    required this.productId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
    "productId": productId,
    "quantity": quantity,
  };
}
