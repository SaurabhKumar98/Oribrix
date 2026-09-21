import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/shared/models/general_model.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/address_response_model.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/site_names_model.dart';

class AddressRemoteDatasourceImpl extends BaseRemoteDatasource
    implements AddressRemoteDatasource {
  final ApiClient apiClient;

  AddressRemoteDatasourceImpl(this.apiClient);

  @override
  Future<AddressResponseModel> getAddresses({required int page}) async {
    try {
      return apiClient.get<AddressResponseModel>(
        url: ApiConstants.allAddresses,
        queryParameters: {"page": page, "limit": 10},

        parser: (json) => AddressResponseModel.fromJson(json),
      );
    } catch (e) {
      handleError(e);
    }
  }

  @override
  Future<List<SiteNameModel>> getSiteNames() async {
    try {
      final response = await apiClient.getMap(url: ApiConstants.sitesNames);

      final List list = response['data'] as List? ?? [];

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
      parser: (json) => json,
    );
  }

  @override
  Future<void> setDefaultAddress({required String addressId}) async {
    await apiClient.patchVoid(
      url: "${ApiConstants.updateAddress}/$addressId",
      data: {"isSelect": true},
    );
  }

  @override
  Future<void> deleteAddress({required String addressId}) async {
    await apiClient.delete(
      url: "${ApiConstants.deleteAddress}/$addressId",
      parser: (json) => json,
    );
  }

  @override
  Future<GeneralModel> updateHomeSelectedAddress({required String addressId}) {
    final url = "${ApiConstants.updateHomeAddress}/$addressId";
    return apiClient.patch(url: url, parser: GeneralModel.fromJson);
  }

  @override
  Future<GeneralModel> updateUserLiveLocation({
    required double lattitude,
    required double longitude,
  }) {
    return apiClient.post(
      url: ApiConstants.userLiveLocation,
      data: {"latitude": lattitude, "longitude": longitude},
      parser: GeneralModel.fromJson,
    );
  }
}
