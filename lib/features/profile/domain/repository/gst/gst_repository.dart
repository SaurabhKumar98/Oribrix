import 'package:dio/dio.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_response_model.dart';

abstract class GstRepository {
  Future<GSTResponseModel> getGstProfile();

  Future<GSTResponseModel> addGSTDetails({required FormData formData});
}
