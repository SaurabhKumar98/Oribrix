import 'package:file_picker/file_picker.dart';

class SubmitRfqRequestModel {
  final String addressId;
  final List<RfqProductRequest> productIds;
  final String notes;
  final DateTime needBy;
  final PlatformFile? document;

  const SubmitRfqRequestModel({
    required this.addressId,
    required this.productIds,
    required this.notes,
    required this.needBy,
    this.document,
  });

  Map<String, dynamic> toJson() {
    return {
      'addressId': addressId,
      'productIds': productIds.map((product) => product.toJson()).toList(),
      'notes': notes,
      'needBy': needBy,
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
