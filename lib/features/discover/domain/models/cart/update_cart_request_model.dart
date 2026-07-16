class UpdateCartRequestModel {
  final String vendorProductId;
  final int quantity;

  const UpdateCartRequestModel({
    required this.vendorProductId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        "vendorProductId": vendorProductId,
        "quantity": quantity,
      };
}