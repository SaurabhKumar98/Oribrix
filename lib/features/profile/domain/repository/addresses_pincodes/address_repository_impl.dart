import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDatasource datasource;

  AddressRepositoryImpl(this.datasource);

  @override
  Future<AddressResponseModel> getAddresses({required int page}) {
    return datasource.getAddresses(page: page);
  }

  @override
  Future<List<SiteNameModel>> getSiteNames() {
    return datasource.getSiteNames();
  }

  @override
  Future<void> saveAddress(AddAddressModel model) {
    return datasource.saveAddress(model);
  }

  @override
  Future<void> updateAddress({
    required String addressId,
    required AddAddressModel model,
  }) {
    return datasource.updateAddress(addressId: addressId, model: model);
  }

  @override
  Future<void> setDefaultAddress({required String addressId}) {
    return datasource.setDefaultAddress(addressId: addressId);
  }

  @override
  Future<void> deleteAddress({required String addressId}) {
    return datasource.deleteAddress(addressId: addressId);
  }

  @override
  Future<GeneralModel> updateHomeSelectedAddress({required String addressId}) {
    return datasource.updateHomeSelectedAddress(addressId: addressId);
  }

  @override
  Future<GeneralModel> updateUserLiveLocation({
    required double lattitude,
    required double longitude,
  }) {
    return datasource.updateUserLiveLocation(
      lattitude: lattitude,
      longitude: longitude,
    );
  }
}
