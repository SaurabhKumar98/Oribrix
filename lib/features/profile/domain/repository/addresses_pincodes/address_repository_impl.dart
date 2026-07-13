import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';

class AddressRepositoryImpl implements AddressRepository {
  final AddressRemoteDatasource datasource;
  AddressRepositoryImpl(this.datasource);
  @override
  Future<List<AddressModel>> getAddresses() {
    return datasource.getAddresses();
  }

  @override
  Future<void> saveAddress(AddAddressModel model) {
    return datasource.saveAddress(model);
  }
}
