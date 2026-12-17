import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

class ProfileRemoteDatasourceImpl extends BaseRemoteDatasource
    implements ProfileRemoteDatasource {
  final ApiClient apiClient;

  ProfileRemoteDatasourceImpl(this.apiClient);

  @override
  Future<ProfileModel> getProfile() async {
    return apiClient.get(
      url: ApiConstants.profile,
      parser: ProfileModel.fromJson,
    );
  }

  @override
  Future<List<ProfileMenuModel>> getBusinessMenus() async {
    return const [
      ProfileMenuModel(
        icon: Icons.business_center_outlined,
        title: 'Projects & sites',
        subtitle: '',
      ),

      ProfileMenuModel(
        icon: Icons.request_quote_outlined,
        title: 'Request a Quote (RFQ)',
        subtitle: 'Bulk / custom orders',
      ),
      ProfileMenuModel(
        icon: Icons.request_quote_outlined,
        title: 'RFQ History',
        subtitle: 'Bulk / custom orders',
      ),
      ProfileMenuModel(
        icon: Icons.foundation_outlined,
        title: 'RMC',
        subtitle: 'Ready-mix concrete',
      ),
      ProfileMenuModel(
        icon: Icons.history_rounded,
        title: 'RMC History',
        subtitle: 'Ready-mix quote requests',
      ),
    ];
  }

  @override
  Future<List<ProfileMenuModel>> getAccountMenus() async {
    return const [
      ProfileMenuModel(
        icon: Icons.location_on_outlined,
        title: 'Saved Addresses & Pincodes',
        subtitle: '',
      ),

      ProfileMenuModel(
        icon: Icons.receipt_long_outlined,
        title: 'GST & Billing',
        subtitle: '',
      ),

      ProfileMenuModel(
        icon: Icons.card_giftcard_outlined,
        title: 'Refer & Earn',
        subtitle: '₹',
      ),

      ProfileMenuModel(
        icon: Icons.card_giftcard_outlined,
        title: 'Claim Vouchers',
        subtitle: '',
      ),
      ProfileMenuModel(
        icon: Icons.assignment_return_outlined,
        title: 'Return History',
        subtitle: '',
      ),
    ];
  }

  @override
  Future<List<ProfileMenuModel>> getPolicies() async {
    return const [
      ProfileMenuModel(
        icon: Icons.description_rounded,
        title: 'Legal & Policies',
        subtitle: '',
      ),
    ];
  }

  @override
  Future<List<ProfileMenuModel>> getSupportMenus() async {
    return const [];
  }

  @override
  Future<List<ProfileMenuModel>> getLogoutMenu() async {
    return const [
      ProfileMenuModel(
        icon: Icons.logout_rounded,
        title: 'Logout',
        subtitle: '',
      ),
      ProfileMenuModel(
        icon: Icons.delete_outline_rounded,
        title: 'Delete Account',
        subtitle: '',
      ),
    ];
  }

  @override
  Future<ProfileModel> updateProfileDetails({
    required String name,
    required String email,
  }) async {
    return apiClient.patch(
      url: ApiConstants.profile,
      data: {"name": name, "email": email},
      parser: ProfileModel.fromJson,
    );
  }

  @override
  Future<ProfileModel> updateProfilePicture(File image) async {
    final formData = FormData.fromMap({
      "photo": await MultipartFile.fromFile(
        image.path,
        filename: image.path.split('/').last,
      ),
    });

    return apiClient.patch(
      url: ApiConstants.profile,
      data: formData,
      parser: ProfileModel.fromJson,
    );
  }
}
