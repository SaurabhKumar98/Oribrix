class CartSummaryModel {
  const CartSummaryModel({
    required this.cartId,
    required this.productCount,
    required this.subTotal,
  });

  final String cartId;
  final int productCount;
  final double subTotal;

  factory CartSummaryModel.fromJson(Map<String, dynamic> json) {
    return CartSummaryModel(
      cartId: json['cartId']?.toString() ?? '',
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0,
    );
  }
}
