class ClaimVoucherResponseModel {
  final bool success;
  final String message;

  const ClaimVoucherResponseModel({
    required this.success,
    required this.message,
  });

  factory ClaimVoucherResponseModel.fromJson(Map<String, dynamic> json) {
    return ClaimVoucherResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }
}
