class ReturnClaimArguments {
  final String orderId;
  final String itemId;
  final String vendorProductId;
  final String productName;
  final String productImage;
  final int quantity;

  const ReturnClaimArguments({
    required this.orderId,
    required this.itemId,
    required this.vendorProductId,
    required this.productName,
    required this.productImage,
    required this.quantity,
  });
}
