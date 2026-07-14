import 'package:housizy/features/profile/domain/datasource/projects_sites/projects_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';

class ProjectsRepositoryImpl implements ProjectsRepository {
  final ProjectsRemoteDatasource remoteDatasource;

  ProjectsRepositoryImpl(this.remoteDatasource);

  @override
  Future<List<ProjectSiteModel>> getProjects() {
    return remoteDatasource.getProjects();
  }

  @override
  Future<String> addProjectSite({
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  }) {
    return remoteDatasource.addProjectSite(
      siteName: siteName,
      siteAddress: siteAddress,
      pincode: pincode,
      members: members,
    );
  }

  @override
  Future<String> deleteProjectSite(String siteId) {
    return remoteDatasource.deleteProjectSite(siteId);
  }
}
