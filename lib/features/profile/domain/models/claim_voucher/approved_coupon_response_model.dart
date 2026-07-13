class ApprovedCouponResponseModel {
  final bool success;
  final String message;
  final List<ApprovedCouponModel> data;

  const ApprovedCouponResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ApprovedCouponResponseModel.fromJson(Map<String, dynamic> json) {
    return ApprovedCouponResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => ApprovedCouponModel.fromJson(e))
          .toList(),
    );
  }
}

class ApprovedCouponModel {
  final String id;
  final String voucherCode;
  final String voucherImage;
  final double amount;
  final String status;
  final String approvedDate;

  const ApprovedCouponModel({
    required this.id,
    required this.voucherCode,
    required this.voucherImage,
    required this.amount,
    required this.status,
    required this.approvedDate,
  });

  factory ApprovedCouponModel.fromJson(Map<String, dynamic> json) {
    return ApprovedCouponModel(
      id: json['_id'] ?? '',
      voucherCode: json['voucherCode'] ?? '',
      voucherImage: json['voucherImage'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      approvedDate: json['approvedDate'] ?? '',
    );
  }
}
