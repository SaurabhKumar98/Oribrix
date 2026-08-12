import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/edit_profile_dialog.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/info_tile.dart';
import 'package:housizy/features/profile/presentation/widgets/logout/logout_bottomsheet.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/menu_container.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/profile_image_picker_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfileBloc(sl<ProfileRepository>())
            ..add(const ProfileInitialLoaded()),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final profile =
            state.profile ??
            const ProfileModel(
              name: "Not found",
              photo: "",
              email: "Not Found",
              mobile: "Not Found",
            );

        return Scaffold(
          backgroundColor: context.appTheme.background,

          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.wp(4),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      AppLogo(size: context.wp(10)),
                      SizedBox(width: context.wp(3)),
                      Text(
                        'Profile',
                        style: TextStyle(
                          fontSize: context.sp(24),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.textPrimary,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.hp(1)),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: context.hp(2)),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(3),
                              vertical: context.hp(2),
                            ),

                            decoration: BoxDecoration(
                              color: context.appTheme.white,

                              borderRadius: BorderRadius.circular(
                                context.radius(32),
                              ),

                              border: Border.all(
                                color: context.appTheme.border,
                                width: 1.5,
                              ),
                            ),

                            child: Column(
                              children: [
                                Align(
                                  alignment: Alignment.topRight,
                                  child: GestureDetector(
                                    onTap: () {
                                      showEditProfileDialog(
                                        context,
                                        name: profile.name,
                                        email: profile.email,
                                      );
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.wp(2),
                                        vertical: context.hp(0.5),
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          context.radius(10),
                                        ),
                                        color: context.appTheme.primary,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.edit,
                                            color: context.appTheme.white,
                                            size: context.radius(15),
                                          ),
                                          SizedBox(width: context.wp(1)),
                                          Text(
                                            "Edit",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: context.appTheme.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Stack(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(context.wp(1)),

                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,

                                        border: Border.all(
                                          color: context.appTheme.border,
                                          width: 2,
                                        ),
                                      ),

                                      child: CircleAvatar(
                                        radius: context.wp(14),
                                        backgroundColor: Colors.grey.shade200,
                                        backgroundImage:
                                            profile.photo.isNotEmpty
                                            ? NetworkImage(profile.photo)
                                            : null,
                                        child: profile.photo.isEmpty
                                            ? Icon(
                                                Icons.person,
                                                size: context.sp(40),
                                                color: Colors.grey,
                                              )
                                            : null,
                                      ),
                                    ),

                                    Positioned(
                                      bottom: 0,
                                      right: 0,

                                      child: GestureDetector(
                                        onTap: () {
                                          showProfileImageDialog(
                                            context,
                                            profile.photo,
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(
                                            context.wp(2.2),
                                          ),

                                          decoration: BoxDecoration(
                                            color: context.appTheme.primary,
                                            shape: BoxShape.circle,

                                            border: Border.all(
                                              color: context.appTheme.white,
                                              width: 3,
                                            ),

                                            boxShadow: [
                                              BoxShadow(
                                                color: context.appTheme.black
                                                    .withValues(alpha: 0.08),
                                                blurRadius: 10,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),

                                          child: Icon(
                                            Icons.camera_alt_rounded,
                                            color: context.appTheme.white,
                                            size: context.sp(16),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: context.hp(2)),

                                Text(
                                  profile.name,
                                  style: TextStyle(
                                    fontSize: context.sp(24),
                                    fontWeight: FontWeight.w800,
                                    color: context.appTheme.textPrimary,
                                    letterSpacing: -0.4,
                                  ),
                                ),

                                SizedBox(height: context.hp(1)),

                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: context.wp(3),
                                  runSpacing: context.hp(1),

                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: context.wp(4),
                                        vertical: context.hp(0.9),
                                      ),

                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFFFF2),

                                        borderRadius: BorderRadius.circular(
                                          context.radius(40),
                                        ),

                                        border: Border.all(
                                          color: context.appTheme.border,
                                        ),
                                      ),

                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,

                                        children: [
                                          Icon(
                                            Icons.verified_rounded,
                                            color: const Color(0xFF1BA34A),
                                            size: context.sp(17),
                                          ),

                                          SizedBox(width: context.wp(1.5)),

                                          Text(
                                            'Verified',
                                            style: TextStyle(
                                              color: const Color(0xFF1BA34A),
                                              fontWeight: FontWeight.w700,
                                              fontSize: context.sp(13.5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: context.hp(3)),

                          Text(
                            'INFORMATION',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1.5)),

                          Column(
                            children: [
                              infoTile(
                                context,
                                icon: Icons.email_outlined,
                                value: profile.email,
                                valueColor: context.appTheme.primary,
                              ),

                              SizedBox(height: context.hp(1.2)),

                              infoTile(
                                context,
                                icon: Icons.phone_outlined,
                                value: profile.mobile,
                              ),
                            ],
                          ),

                          SizedBox(height: context.hp(1.2)),

                          Text(
                            'WORKSPACE',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1.5)),

                          menuContainer(
                            context,
                            menus: state.businessMenus,

                            onTap: (menu) {
                              if (menu.title == 'Projects & sites') {
                                context.push(AppRoutes.projectsAndSites);
                              }

                              if (menu.title == 'Team & approvals') {
                                context.push(AppRoutes.teamAndApprovals);
                              }

                              if (menu.title == 'Request a Quote (RFQ)') {
                                context.push(AppRoutes.rfq);
                              }
                            },
                          ),

                          SizedBox(height: context.hp(3)),

                          Text(
                            'ACCOUNT',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1.5)),

                          menuContainer(
                            context,
                            menus: state.accountMenus,
                            onTap: (menu) {
                              if (menu.title == 'Saved Addresses & Pincodes') {
                                context.push(AppRoutes.addressPincodes);
                              }

                              if (menu.title ==
                                  'GST, billing & payment methods') {
                                context.push(AppRoutes.gstBilling);
                              }

                              if (menu.title == 'Refer & Earn') {
                                context.push(AppRoutes.referEarn);
                              }
                              if (menu.title == 'Claim Vouchers') {
                                context.push(AppRoutes.claimVoucher);
                              }
                            },
                          ),

                          SizedBox(height: context.hp(3)),

                          Text(
                            'SUPPORT',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1.5)),

                          menuContainer(
                            context,
                            menus: state.supportMenus,
                            onTap: (menu) {
                              if (menu.title ==
                                  'Return / issue / damage claim') {
                                context.push(AppRoutes.returnClaim);
                              }

                              if (menu.title == 'Help & support · WhatsApp') {}
                            },
                          ),

                          SizedBox(height: context.hp(3)),

                          menuContainer(
                            context,
                            menus: state.logoutMenu,
                            onTap: (menu) {
                              if (menu.title == 'Logout') {
                                showLogoutBottomsheet(context);
                              }
                            },
                          ),

                          SizedBox(height: context.hp(3)),

                          Center(
                            child: Text(
                              'ORIBRIX v1.0.0',
                              style: TextStyle(
                                fontSize: context.sp(14),
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                          ),

                          SizedBox(height: context.hp(4)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
