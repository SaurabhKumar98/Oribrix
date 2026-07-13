import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';

abstract class AddressRemoteDatasource {
  Future<List<AddressModel>> getAddresses();
  Future<void> saveAddress(AddAddressModel model);
}
