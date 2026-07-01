import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';

abstract class ProjectsRemoteDatasource {
  Future<List<ProjectSiteModel>> getProjects();
}
