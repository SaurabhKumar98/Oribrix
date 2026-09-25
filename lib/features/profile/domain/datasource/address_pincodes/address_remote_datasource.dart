import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

abstract class AddressRemoteDatasource {
  Future<AddressResponseModel> getAddresses({required int page});

  Future<List<SiteNameModel>> getSiteNames();

  Future<void> saveAddress(AddAddressModel model);

  Future<void> updateAddress({
    required String addressId,
    required AddAddressModel model,
  });

  Future<void> setDefaultAddress({required String addressId});

  Future<void> deleteAddress({required String addressId});

  Future<GeneralModel> updateHomeSelectedAddress({required String addressId});

  Future<GeneralModel> updateUserLiveLocation({
    required double lattitude,
    required double longitude,
  });
}
