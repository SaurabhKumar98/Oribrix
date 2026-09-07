import 'package:dio/src/form_data.dart';
import 'package:housizy/features/profile/domain/datasource/gst/gst_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_response_model.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository.dart';

class GstRepositoryImpl implements GstRepository {
  final GstRemoteDatasource remoteDatasource;

  GstRepositoryImpl(this.remoteDatasource);

  @override
  Future<GSTResponseModel> getGstProfile() {
    return remoteDatasource.getGstProfile();
  }

  @override
  Future<GSTResponseModel> addGSTDetails({required FormData formData}) {
    return remoteDatasource.addGSTDetails(formData: formData);
  }
}
