import 'package:file_picker/file_picker.dart';

class SubmitRfqRequestModel {
  final String addressId;
  final List<RfqProductRequest> productIds;
  final String notes;
  final PlatformFile? document;

  const SubmitRfqRequestModel({
    required this.addressId,
    required this.productIds,
    required this.notes,
    this.document,
  });

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'productIds': productIds.map((product) => product.toJson()).toList(),
      'notes': notes,

      // For logging/debugging only.
      'document': document?.name,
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
