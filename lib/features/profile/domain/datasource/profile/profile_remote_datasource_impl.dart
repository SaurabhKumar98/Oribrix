import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:housizy/core/constants/api_constants.dart';
import 'package:housizy/core/utils/base_datasource_handler.dart';
import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

class ProfileRemoteDatasourceImpl extends BaseRemoteDatasource
    implements ProfileRemoteDatasource {
  final Dio dio;

  ProfileRemoteDatasourceImpl(this.dio);

  @override
  Future<ProfileModel> getProfile() async {
    try {
      final response = await dio.get(ApiConstants.profile);

      final data = validateResponse(response);
      debugPrint(data.toString());
      return ProfileModel.fromJson(data['data']);
    } catch (e) {
      handleError(e);
    }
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
        icon: Icons.groups_2_outlined,
        title: 'Team & approvals',
        subtitle: '',
      ),

      ProfileMenuModel(
        icon: Icons.request_quote_outlined,
        title: 'Request a Quote (RFQ)',
        subtitle: 'Bulk / custom orders',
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
        title: 'GST, billing & payment methods',
        subtitle: '',
      ),

      ProfileMenuModel(
        icon: Icons.card_giftcard_outlined,
        title: 'Refer & Earn',
        subtitle: '₹500 per converted invite',
      ),

      ProfileMenuModel(
        icon: Icons.card_giftcard_outlined,
        title: 'Claim Vouchers',
        subtitle: '',
      ),
    ];
  }

  @override
  Future<List<ProfileMenuModel>> getSupportMenus() async {
    return const [
      ProfileMenuModel(
        icon: Icons.assignment_return_outlined,
        title: 'Return / issue / damage claim',
        subtitle: '',
      ),

      ProfileMenuModel(
        icon: Icons.support_agent_outlined,
        title: 'Help & support · WhatsApp',
        subtitle: '',
      ),
    ];
  }

  @override
  Future<List<ProfileMenuModel>> getLogoutMenu() async {
    return const [
      ProfileMenuModel(
        icon: Icons.logout_rounded,
        title: 'Logout',
        subtitle: '',
      ),
    ];
  }
}
