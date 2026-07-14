import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

abstract class AddressRemoteDatasource {
  Future<List<AddressModel>> getAddresses();

  Future<List<SiteNameModel>> getSiteNames();

  Future<void> saveAddress(AddAddressModel model);

  Future<void> updateAddress({
    required String addressId,
    required AddAddressModel model,
  });
}
