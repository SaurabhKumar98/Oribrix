class ProductRatingsResponseModel {
  final bool success;
  final String message;
  final ProductRatingsDataModel? data;

  const ProductRatingsResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory ProductRatingsResponseModel.fromJson(Map<String, dynamic> json) {
    return ProductRatingsResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] == null
          ? null
          : ProductRatingsDataModel.fromJson(json['data']),
    );
  }
}

class ProductRatingsDataModel {
  final List<ProductReviewModel> reviews;
  final ProductReviewsPaginationModel pagination;

  const ProductRatingsDataModel({
    this.reviews = const [],
    required this.pagination,
  });

  factory ProductRatingsDataModel.fromJson(Map<String, dynamic> json) {
    return ProductRatingsDataModel(
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((e) => ProductReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: ProductReviewsPaginationModel.fromJson(
        json['pagination'] ?? {},
      ),
    );
  }
}

class ProductReviewModel {
  final String reviewId;
  final String name;
  final String rating;
  final String comment;
  final String profileImg;

  const ProductReviewModel({
    required this.reviewId,
    required this.name,
    required this.rating,
    required this.comment,
    required this.profileImg,
  });

  factory ProductReviewModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewModel(
      reviewId: json['reviewId'] ?? '',
      name: json['name'] ?? '',
      rating: json['rating']?.toString() ?? '',
      comment: json['comment'] ?? '',
      profileImg: json['profileImg'] ?? '',
    );
  }
}

class ProductReviewsPaginationModel {
  final int page;
  final int limit;
  final int totalItems;
  final int totalPages;

  const ProductReviewsPaginationModel({
    required this.page,
    required this.limit,
    required this.totalItems,
    required this.totalPages,
  });

  factory ProductReviewsPaginationModel.fromJson(Map<String, dynamic> json) {
    return ProductReviewsPaginationModel(
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 10,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? 0,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
    );
  }
}
