import 'package:equatable/equatable.dart';

class ApprovedVouchersResponseModel extends Equatable {
  final bool success;
  final String message;
  final ApprovedVouchersDataModel data;

  const ApprovedVouchersResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ApprovedVouchersResponseModel.fromJson(Map<String, dynamic> json) {
    return ApprovedVouchersResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: ApprovedVouchersDataModel.fromJson(
        json['data'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'success': success, 'message': message, 'data': data.toJson()};
  }

  @override
  List<Object?> get props => [success, message, data];
}

class ApprovedVouchersDataModel extends Equatable {
  final List<ApprovedVoucherModel> vouchers;
  final PaginationModel pagination;

  const ApprovedVouchersDataModel({
    required this.vouchers,
    required this.pagination,
  });

  factory ApprovedVouchersDataModel.fromJson(Map<String, dynamic> json) {
    return ApprovedVouchersDataModel(
      vouchers: (json['coupons'] as List<dynamic>? ?? [])
          .map((e) => ApprovedVoucherModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: PaginationModel.fromJson(
        json['pagination'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coupons': vouchers.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [vouchers, pagination];
}

class ApprovedVoucherModel extends Equatable {
  final String id;
  final String slug;
  final String uniqueId;
  final String img;
  final double amount;
  final double? percentage;
  final String status;
  final String createdAt;
  final String updatedAt;

  const ApprovedVoucherModel({
    required this.id,
    required this.slug,
    required this.uniqueId,
    required this.img,
    required this.amount,
    this.percentage,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ApprovedVoucherModel.fromJson(Map<String, dynamic> json) {
    return ApprovedVoucherModel(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      uniqueId: json['uniqueId']?.toString() ?? '',
      img: json['img']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      percentage: (json['percentage'] as num?)?.toDouble(),
      status: json['status']?.toString() ?? '',
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'uniqueId': uniqueId,
      'img': img,
      'amount': amount,
      'percentage': percentage,
      'status': status,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    uniqueId,
    img,
    amount,
    percentage,
    status,
    createdAt,
    updatedAt,
  ];
}

class PaginationModel extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const PaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory PaginationModel.fromJson(Map<String, dynamic> json) {
    return PaginationModel(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'page': page,
      'limit': limit,
      'total': total,
      'totalPages': totalPages,
    };
  }

  @override
  List<Object?> get props => [page, limit, total, totalPages];
}
