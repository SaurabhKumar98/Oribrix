import 'package:housizy/features/rmc/domain/datasource/rmc_remote_datasource.dart';
import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/submit_rmc_lead_request.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';

class RmcRepositoryImpl implements RmcRepository {
  final RmcRemoteDatasource datasource;

  RmcRepositoryImpl(this.datasource);

  @override
  Future<RmcListingsPage> getListings({
    int page = 1,
    int limit = 10,
    String? category,
  }) {
    return datasource.getListings(page: page, limit: limit, category: category);
  }

  @override
  Future<RmcListing> getListing(String id) {
    return datasource.getListing(id);
  }

  @override
  Future<RmcLead> submitLead(SubmitRmcLeadRequest request) {
    return datasource.submitLead(request);
  }

  @override
  Future<RmcLeadsPage> getMyLeads({int page = 1, int limit = 10}) {
    return datasource.getMyLeads(page: page, limit: limit);
  }
}
