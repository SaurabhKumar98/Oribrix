import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

class AddressRemoteDatasourceImpl extends BaseRemoteDatasource
    implements AddressRemoteDatasource {
  final ApiClient apiClient;

  AddressRemoteDatasourceImpl(this.apiClient);

  @override
  Future<List<AddressModel>> getAddresses() async {
    try {
      return await apiClient.get<List<AddressModel>>(
        url: ApiConstants.allAddresses,
        parser: (json) {
          final List data = json['data'] as List;

          return data.map((e) => AddressModel.fromJson(e)).toList();
        },
      );
    } catch (e) {
      handleError(e);
    }
  }

  @override
  Future<List<SiteNameModel>> getSiteNames() async {
    try {
      final response = await apiClient.getMap(url: ApiConstants.sitesNames);

      final List list = response['data'] ?? [];

      return list
          .map((e) => SiteNameModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      handleError(e);
    }
  }

  @override
  Future<void> saveAddress(AddAddressModel model) async {
    await apiClient.postVoid(
      url: ApiConstants.addAddress,
      data: model.toJson(),
    );
  }

  @override
  Future<void> updateAddress({
    required String addressId,
    required AddAddressModel model,
  }) async {
    await apiClient.patch(
      url: "${ApiConstants.updateAddress}/$addressId",
      data: model.toJson(),
      parser: AddAddressModel.fromJson,
    );
  }
}
