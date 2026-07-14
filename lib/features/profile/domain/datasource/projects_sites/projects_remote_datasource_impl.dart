import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/projects_sites/projects_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';

class ProjectsRemoteDatasourceImpl extends BaseRemoteDatasource
    implements ProjectsRemoteDatasource {
  final ApiClient apiClient;

  ProjectsRemoteDatasourceImpl(this.apiClient);

  @override
  Future<List<ProjectSiteModel>> getProjects() async {
    try {
      return apiClient.get(
        url: ApiConstants.projectsAndSites,
        parser: (json) {
          final List list = json['data'] ?? [];

          return list.map((e) => ProjectSiteModel.fromJson(e)).toList();
        },
      );
    } catch (e) {
      handleError(e);
    }
  }

  @override
  Future<String> addProjectSite({
    required String siteName,
    required String siteAddress,
    required String pincode,
    required List<String> members,
  }) async {
    return apiClient.post(
      url: ApiConstants.addSite,
      data: {
        "siteName": siteName,
        "siteAddress": siteAddress,
        "pinCode": pincode,
        "members": members,
      },
      parser: (json) =>
          json["message"]?.toString() ?? "Site added successfully",
    );
  }

  @override
  Future<String> deleteProjectSite(String siteId) async {
    return apiClient.delete(
      url: "${ApiConstants.deleteSite}/$siteId",
      parser: (json) =>
          json["message"]?.toString() ?? "Site deleted successfully",
    );
  }
}
