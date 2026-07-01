import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';

class AddressRemoteDatasourceImpl implements AddressRemoteDatasource {
  @override
  Future<List<AddressModel>> getAddresses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      AddressModel(
        type: 'SITE',
        title: 'Site A-04 · KR Puram',
        address: 'Old Madras Rd, near Hopefarm, Bengaluru 560048',
        tag: '90 min ETA',
        isDefault: true,
      ),
      AddressModel(
        type: 'WAREHOUSE',
        title: 'Central Yard',
        address: 'Survey 44, Hoskote Industrial Area 562114',
        tag: 'Bulk dispatch',
        isDefault: false,
      ),
      AddressModel(
        type: 'OFFICE',
        title: 'HQ · MG Road',
        address: 'No. 24, MG Road, Bengaluru 560001',
        tag: 'Invoice only',
        isDefault: false,
      ),
    ];
  }

  @override
  Future<void> saveAddress(AddAddressModel model) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
