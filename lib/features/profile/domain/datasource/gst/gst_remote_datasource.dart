import 'package:dio/dio.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_response_model.dart';

abstract class GstRemoteDatasource {
  Future<GSTResponseModel> getGstProfile();

  Future<GSTResponseModel> addGSTDetails({required FormData formData});
}
