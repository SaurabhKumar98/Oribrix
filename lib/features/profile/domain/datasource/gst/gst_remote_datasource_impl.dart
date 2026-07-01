import 'package:housizy/features/profile/domain/datasource/gst/gst_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_document_model.dart';
import 'package:housizy/features/profile/domain/models/gst/gst_profile_model.dart';

class GstRemoteDatasourceImpl implements GstRemoteDatasource {
  @override
  Future<GstProfileModel> getGstProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));

    return const GstProfileModel(
      companyName: 'Acme Construction Pvt Ltd',
      gstin: '27ABCDE1234F1Z5',
      pan: 'ABCDE1234F',
      state: 'Karnataka (29)',
      billingAddress: 'No. 24, MG Road, Whitefield,\nBengaluru 560066',
    );
  }

  @override
  Future<List<GstDocumentModel>> getDocuments() async {
    return const [
      GstDocumentModel(
        title: 'GST Certificate.pdf',
        subtitle: 'Verified · 14 Jan 2026',
      ),

      GstDocumentModel(
        title: 'PAN Card.pdf',
        subtitle: 'Verified · 14 Jan 2026',
      ),

      GstDocumentModel(
        title: 'Trade License.pdf',
        subtitle: 'Expires 31 Mar 2027',
      ),
    ];
  }
}
