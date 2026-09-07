import 'package:equatable/equatable.dart';

class RequestClaimResponseModel extends Equatable {
  final bool success;
  final String message;
  final RequestClaimModel data;

  const RequestClaimResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory RequestClaimResponseModel.fromJson(Map<String, dynamic> json) {
    return RequestClaimResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: RequestClaimModel.fromJson(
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

class RequestClaimModel extends Equatable {
  final String id;
  final String slug;
  final String img;
  final String status;
  final ClaimUserModel user;
  final String createdAt;
  final String updatedAt;

  const RequestClaimModel({
    required this.id,
    required this.slug,
    required this.img,
    required this.status,
    required this.user,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RequestClaimModel.fromJson(Map<String, dynamic> json) {
    return RequestClaimModel(
      id: json['id']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      img: json['img']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      user: ClaimUserModel.fromJson(json['user'] ?? const <String, dynamic>{}),
      createdAt: json['createdAt']?.toString() ?? '',
      updatedAt: json['updatedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      'img': img,
      'status': status,
      'user': user.toJson(),
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  @override
  List<Object?> get props => [
    id,
    slug,
    img,
    status,
    user,
    createdAt,
    updatedAt,
  ];
}

class ClaimUserModel extends Equatable {
  final String userId;
  final String name;
  final String email;
  final String mobile;

  const ClaimUserModel({
    required this.userId,
    required this.name,
    required this.email,
    required this.mobile,
  });

  factory ClaimUserModel.fromJson(Map<String, dynamic> json) {
    return ClaimUserModel(
      userId: json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'userId': userId, 'name': name, 'email': email, 'mobile': mobile};
  }

  @override
  List<Object?> get props => [userId, name, email, mobile];
}
