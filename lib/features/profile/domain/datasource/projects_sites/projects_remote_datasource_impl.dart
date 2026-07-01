import 'package:housizy/features/profile/domain/datasource/projects_sites/projects_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/projects_sites/project_site_model.dart';

class ProjectsRemoteDatasourceImpl implements ProjectsRemoteDatasource {
  @override
  Future<List<ProjectSiteModel>> getProjects() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return const [
      ProjectSiteModel(
        siteName: 'Site B-12 Whitefield',
        amount: '₹4.2L this month',
        isActive: true,
      ),

      ProjectSiteModel(
        siteName: 'Site A-04 Hebbal',
        amount: '₹1.8L',
        isActive: true,
      ),

      ProjectSiteModel(
        siteName: 'Site C-09 Sarjapur',
        amount: '₹0',
        isActive: false,
      ),
    ];
  }
}
