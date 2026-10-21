class SuggestedProductModel {
  final String productId;
  final String name;
  final String thumbnail;
  final String brandName;
  final String unit;
  final double mrp;
  final double sellingPrice;
  final int discountPercentage;
  final int stockQuantity;
  final int minOrderQuantity;
  final String rating;
  final int totalReviews;
  final bool isAvailable;

  const SuggestedProductModel({
    required this.productId,
    required this.name,
    required this.thumbnail,
    required this.brandName,
    required this.unit,
    required this.mrp,
    required this.sellingPrice,
    required this.discountPercentage,
    required this.stockQuantity,
    required this.minOrderQuantity,
    required this.rating,
    required this.totalReviews,
    required this.isAvailable,
  });

  bool get canAdd => isAvailable && stockQuantity > 0;

  factory SuggestedProductModel.fromJson(Map<String, dynamic> json) {
    final thumb = json['thumbnail']?.toString() ?? '';
    final image = json['image']?.toString() ?? '';

    return SuggestedProductModel(
      productId: json['productId']?.toString() ?? '',
      name: json['productName']?.toString() ?? json['name']?.toString() ?? '',
      thumbnail: thumb.isNotEmpty ? thumb : image,
      brandName: json['brandName']?.toString() ?? '',
      unit: json['unit']?.toString() ?? '',
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0,
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0,
      discountPercentage: (json['discountPercentage'] as num?)?.toInt() ?? 0,
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
      minOrderQuantity: (json['minOrderQuantity'] as num?)?.toInt() ?? 1,
      rating: json['rating']?.toString() ?? '',
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
      isAvailable: json['isAvailable'] ?? false,
    );
  }
}