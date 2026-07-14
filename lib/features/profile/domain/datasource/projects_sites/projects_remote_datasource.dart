import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';

abstract class ProjectsRemoteDatasource {
  Future<List<ProjectSiteModel>> getProjects();

  Future<String> addProjectSite({
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  });

  Future<String> deleteProjectSite(String siteId);
}
