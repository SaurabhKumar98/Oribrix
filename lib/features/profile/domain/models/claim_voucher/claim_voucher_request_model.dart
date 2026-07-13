class ClaimVoucherRequestModel {
  final String image;

  const ClaimVoucherRequestModel({required this.image});

  Map<String, dynamic> toJson() {
    return {'image': image};
  }
}
