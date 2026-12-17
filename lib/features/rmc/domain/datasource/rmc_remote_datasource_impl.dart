import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/features/rmc/domain/datasource/rmc_remote_datasource.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/submit_rmc_lead_request.dart';

class RmcRemoteDatasourceImpl implements RmcRemoteDatasource {
  final ApiClient apiClient;

  RmcRemoteDatasourceImpl(this.apiClient);

  @override
  Future<RmcListingsPage> getListings({
    int page = 1,
    int limit = 10,
    String? category,
  }) {
    final selected = category?.trim();
    return apiClient.get(
      url: ApiConstants.rmcListings,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (selected != null && selected.isNotEmpty) 'category': selected,
      },
      parser: RmcListingsPage.fromJson,
    );
  }

  @override
  Future<RmcListing> getListing(String id) {
    return apiClient.get(
      url: '${ApiConstants.rmcListings}/${Uri.encodeComponent(id)}',
      parser: parseRmcListingEnvelope,
    );
  }

  @override
  Future<RmcLead> submitLead(SubmitRmcLeadRequest request) {
    return apiClient.post(
      url: ApiConstants.rmcLeads,
      data: request.toJson(),
      parser: parseRmcLeadEnvelope,
    );
  }

  @override
  Future<RmcLeadsPage> getMyLeads({int page = 1, int limit = 10}) {
    return apiClient.get(
      url: ApiConstants.rmcMyLeads,
      queryParameters: {'page': page, 'limit': limit},
      parser: RmcLeadsPage.fromJson,
    );
  }
}
