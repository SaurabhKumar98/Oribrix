import 'package:housizy/features/profile/domain/models/gst/gst_document_model.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_profile_model.dart';

abstract class GstRepository {
  Future<GstProfileModel> getGstProfile();

  Future<List<GstDocumentModel>> getDocuments();
}
