class CartResponseModel {
  final bool success;
  final String message;
  final CartDataModel? data;

  const CartResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    return CartResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null
          ? CartDataModel.fromJson(json['data'])
          : null,
    );
  }
}

class CartDataModel {
  final String cartId;
  final String userId;
  final List<CartItemModel> items;
  final double cartTotal;

  const CartDataModel({
    required this.cartId,
    required this.userId,
    required this.items,
    required this.cartTotal,
  });

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    return CartDataModel(
      cartId: json['cartId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      items: (json['items'] as List? ?? [])
          .map((e) => CartItemModel.fromJson(e))
          .toList(),
      cartTotal: (json['cartTotal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartId': cartId,
      'userId': userId,
      'items': items.map((e) => e.toJson()).toList(),
      'cartTotal': cartTotal,
    };
  }
}

class CartItemModel {
  final String cartItemId;
  final String productName;
  final String image;
  final int quantity;
  final double price;
  final double totalAmount;
  final String vendorId;
  final int stockQuantity;

  const CartItemModel({
    required this.cartItemId,
    required this.productName,
    required this.image,
    required this.quantity,
    required this.price,
    required this.totalAmount,
    required this.vendorId,
    required this.stockQuantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      cartItemId: json['cartItemId']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      vendorId: json['vendorId']?.toString() ?? '',
      stockQuantity: json['stockQuantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cartItemId': cartItemId,
      'productName': productName,
      'image': image,
      'quantity': quantity,
      'price': price,
      'totalAmount': totalAmount,
      'vendorId': vendorId,
      'stockQuantity': stockQuantity,
    };
  }
}