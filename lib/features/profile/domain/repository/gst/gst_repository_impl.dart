import 'package:housizy/features/profile/domain/datasource/gst/gst_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_document_model.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_profile_model.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository.dart';

class GstRepositoryImpl implements GstRepository {
  final GstRemoteDatasource remoteDatasource;

  GstRepositoryImpl(this.remoteDatasource);

  @override
  Future<GstProfileModel> getGstProfile() {
    return remoteDatasource.getGstProfile();
  }

  @override
  Future<List<GstDocumentModel>> getDocuments() {
    return remoteDatasource.getDocuments();
  }
}
