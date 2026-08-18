import 'package:dio/dio.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/profile/domain/datasource/gst/gst_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_response_model.dart';

class GstRemoteDatasourceImpl implements GstRemoteDatasource {
  final ApiClient apiClient;

  GstRemoteDatasourceImpl(this.apiClient);
  @override
  Future<GSTResponseModel> getGstProfile() async {
    return apiClient.get(
      url: ApiConstants.gst,
      parser: GSTResponseModel.fromJson,
    );
  }

  @override
  Future<GSTResponseModel> addGSTDetails({required FormData formData}) {
    return apiClient.patch(
      url: ApiConstants.gst,
      data: formData,
      parser: GSTResponseModel.fromJson,
    );
  }
}
