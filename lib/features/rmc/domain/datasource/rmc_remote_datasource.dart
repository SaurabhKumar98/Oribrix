import 'package:housizy/features/rmc/domain/models/rmc_lead.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/models/submit_rmc_lead_request.dart';

abstract class RmcRemoteDatasource {
  Future<RmcListingsPage> getListings({
    int page = 1,
    int limit = 10,
    String? category,
  });

  Future<RmcListing> getListing(String id);

  Future<RmcLead> submitLead(SubmitRmcLeadRequest request);

  Future<RmcLeadsPage> getMyLeads({int page = 1, int limit = 10});
}
