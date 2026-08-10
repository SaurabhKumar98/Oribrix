class SubmitRfqRequestModel {
  final String addressId;
  final List<RfqProductRequest> productIds;
  final String notes;

  const SubmitRfqRequestModel({
    required this.addressId,
    required this.productIds,
    required this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'productIds': productIds.map((product) => product.toJson()).toList(),
      'notes': notes,
    };
  }
}

class RfqProductRequest {
  final String productId;
  final int quantity;

  const RfqProductRequest({required this.productId, required this.quantity});

  Map<String, dynamic> toJson() {
    return {'productId': productId, 'quantity': quantity};
  }
}
