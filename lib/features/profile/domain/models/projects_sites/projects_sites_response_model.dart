import 'project_site_model.dart';

class ProjectsSitesResponseModel {
  final bool success;
  final String message;
  final List<ProjectSiteModel> data;

  const ProjectsSitesResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ProjectsSitesResponseModel.fromJson(Map<String, dynamic> json) {
    return ProjectsSitesResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: (json['data'] as List<dynamic>? ?? [])
          .map((e) => ProjectSiteModel.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data.map((e) => e.toJson()).toList(),
    };
  }
}
