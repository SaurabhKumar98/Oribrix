import 'package:flutter/material.dart';
import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_menu_model.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';

class ProfileRemoteDatasourceImpl implements ProfileRemoteDatasource {
  @override
  Future<ProfileModel> getProfile() async {
    return const ProfileModel(
      image: 'assets/images/home.jpg',
      username: '@rameshk_acme',
      name: 'Ramesh',
      tier: 'Gold Tier',
      joinedYear: '2024',
      orders: 42,
      sites: 4,
      oneTap: 8,
      description:
          'Civil contractor running multi-site projects across Whitefield & KR Puram.',
    );
  }

  @override
  Future<List<ProfileMenuModel>> getBusinessMenus() async {
    return const [
      ProfileMenuModel(
        icon: Icons.business_center_outlined,
        title: 'Projects & sites',
        subtitle: '3 Active',
      ),

      ProfileMenuModel(
        icon: Icons.groups_2_outlined,
        title: 'Team & approvals',
        subtitle: '2 pending',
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
