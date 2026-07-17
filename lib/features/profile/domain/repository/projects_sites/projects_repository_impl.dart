import 'package:housizy/features/profile/domain/datasource/projects_sites/projects_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/projects_sites_response_model.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';

class ProjectsRepositoryImpl implements ProjectsRepository {
  final ProjectsRemoteDatasource remoteDatasource;

  ProjectsRepositoryImpl(this.remoteDatasource);

  @override
  Future<ProjectSiteResponseModel> getProjects({int page = 1, int limit = 10}) {
    return remoteDatasource.getProjects(page: page, limit: limit);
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
  Future<String> updateProjectSite({
    required String siteId,
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  }) {
    return remoteDatasource.updateProjectSite(
      siteId: siteId,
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
