import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';

abstract class ProjectsRemoteDatasource {
  Future<ProjectSiteResponseModel> getProjects({required int page});

  Future<String> addProjectSite({
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  });

  Future<String> updateProjectSite({
    required String siteId,
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  });

  Future<String> deleteProjectSite(String siteId);
}
