import 'package:equatable/equatable.dart';

class ProjectSiteResponseModel extends Equatable {
  final bool success;
  final String message;
  final ProjectSiteDataModel data;

  const ProjectSiteResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ProjectSiteResponseModel.fromJson(Map<String, dynamic> json) {
    return ProjectSiteResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: ProjectSiteDataModel.fromJson(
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

class ProjectSiteDataModel extends Equatable {
  final List<ProjectSiteModel> sites;
  final ProjectsPaginationModel pagination;

  const ProjectSiteDataModel({required this.sites, required this.pagination});

  factory ProjectSiteDataModel.fromJson(Map<String, dynamic> json) {
    return ProjectSiteDataModel(
      sites: (json['sites'] as List<dynamic>? ?? [])
          .map((e) => ProjectSiteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: ProjectsPaginationModel.fromJson(
        json['pagination'] ?? const <String, dynamic>{},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sites': sites.map((e) => e.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }

  @override
  List<Object?> get props => [sites, pagination];
}

class ProjectSiteModel extends Equatable {
  final String siteId;
  final String siteName;
  final String siteAddress;
  final String pincode;
  final int members;

  const ProjectSiteModel({
    required this.siteId,
    required this.siteName,
    required this.siteAddress,
    required this.pincode,
    required this.members,
  });

  factory ProjectSiteModel.fromJson(Map<String, dynamic> json) {
    return ProjectSiteModel(
      siteId: json['siteId']?.toString() ?? '',
      siteName: json['siteName']?.toString() ?? '',
      siteAddress: json['siteAddress']?.toString() ?? '',
      pincode: json['pincode']?.toString() ?? '',
      members: json['members'] is int
          ? json['members']
          : int.tryParse(json['members'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'siteId': siteId,
      'siteName': siteName,
      'siteAddress': siteAddress,
      'pincode': pincode,
      'members': members,
    };
  }

  ProjectSiteModel copyWith({
    String? siteId,
    String? siteName,
    String? siteAddress,
    String? pincode,
    int? members,
  }) {
    return ProjectSiteModel(
      siteId: siteId ?? this.siteId,
      siteName: siteName ?? this.siteName,
      siteAddress: siteAddress ?? this.siteAddress,
      pincode: pincode ?? this.pincode,
      members: members ?? this.members,
    );
  }

  @override
  List<Object?> get props => [siteId, siteName, siteAddress, pincode, members];
}

class ProjectsPaginationModel extends Equatable {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const ProjectsPaginationModel({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory ProjectsPaginationModel.fromJson(Map<String, dynamic> json) {
    return ProjectsPaginationModel(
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
