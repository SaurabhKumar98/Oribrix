import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';

abstract class ProjectsRemoteDatasource {
  Future<ProjectSiteResponseModel> getProjects({int page = 1, int limit = 10});

  /// Add Project Site
  Future<String> addProjectSite({
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  });

  /// Update Project Site
  Future<String> updateProjectSite({
    required String siteId,
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  });

  /// Delete Project Site
  Future<String> deleteProjectSite(String siteId);
}
