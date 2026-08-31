import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/edit_profile_dialog.dart';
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
                  SizedBox(height: context.hp(0.5)),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: context.hp(2)),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(2.5),
                              vertical: context.hp(2),
                            ),
                            decoration: BoxDecoration(
                              color: context.appTheme.white,
                              borderRadius: BorderRadius.circular(
                                context.radius(20),
                              ),
                              border: Border.all(
                                color: context.appTheme.border,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: context.wp(25),
                                      height: context.wp(25),
                                      padding: EdgeInsets.all(context.wp(1)),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey.shade200,
                                        border: Border.all(
                                          color: context.appTheme.border,
                                          width: 1,
                                        ),
                                      ),
                                      child: ClipOval(
                                        child: profile.photo.isNotEmpty
                                            ? AppCachedImage(
                                                imageUrl: profile.photo,
                                                fit: BoxFit.cover,
                                              )
                                            : Icon(
                                                Icons.person_rounded,
                                                size: context.sp(38),
                                                color: context.appTheme.primary,
                                              ),
                                      ),
                                    ),

                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: GestureDetector(
                                        onTap: () {
                                          showProfileImageDialog(
                                            context,
                                            profile.photo,
                                          );
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(
                                            context.wp(1.8),
                                          ),
                                          decoration: BoxDecoration(
                                            color: context.appTheme.primary,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: context.appTheme.white,
                                              width: 2.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: context.appTheme.black
                                                    .withValues(alpha: 0.08),
                                                blurRadius: 8,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            Icons.camera_alt_rounded,
                                            color: context.appTheme.white,
                                            size: context.sp(14),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(width: context.wp(4)),

                                Expanded(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        profile.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: context.sp(19),
                                          fontWeight: FontWeight.w800,
                                          color: context.appTheme.textPrimary,
                                          height: 1.15,
                                          letterSpacing: -0.3,
                                        ),
                                      ),

                                      SizedBox(height: context.hp(0.8)),

                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.email_outlined,
                                            size: context.sp(15),
                                            color:
                                                context.appTheme.textSecondary,
                                          ),
                                          SizedBox(width: context.wp(1.5)),
                                          Expanded(
                                            child: Text(
                                              profile.email,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: context.sp(12.5),
                                                fontWeight: FontWeight.w500,
                                                color: context
                                                    .appTheme
                                                    .textSecondary,
                                                height: 1.3,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      SizedBox(height: context.hp(0.8)),

                                      Row(
                                        children: [
                                          Icon(
                                            Icons.phone_outlined,
                                            size: context.sp(15),
                                            color:
                                                context.appTheme.textSecondary,
                                          ),
                                          SizedBox(width: context.wp(1.5)),
                                          Expanded(
                                            child: Text(
                                              profile.mobile,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: context.sp(12.5),
                                                fontWeight: FontWeight.w500,
                                                color: context
                                                    .appTheme
                                                    .textSecondary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: context.hp(0.5)),

                                      Align(
                                        alignment: Alignment.bottomRight,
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
                                              horizontal: context.wp(2.5),
                                              vertical: context.hp(0.5),
                                            ),
                                            decoration: BoxDecoration(
                                              color: context.appTheme.primary,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    context.radius(10),
                                                  ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.edit_rounded,
                                                  color: context.appTheme.white,
                                                  size: context.sp(14),
                                                ),
                                                SizedBox(width: context.wp(1)),
                                                Text(
                                                  'Edit',
                                                  style: TextStyle(
                                                    fontSize: context.sp(12.5),
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        context.appTheme.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: context.hp(2)),

                          Text(
                            'WORKSPACE',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1)),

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

                          SizedBox(height: context.hp(2)),

                          Text(
                            'ACCOUNT',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1)),

                          menuContainer(
                            context,
                            menus: state.accountMenus,
                            onTap: (menu) {
                              if (menu.title == 'Saved Addresses & Pincodes') {
                                context.push(AppRoutes.addressPincodes);
                              }

                              if (menu.title == 'GST & Billing') {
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

                          SizedBox(height: context.hp(2)),

                          Text(
                            'POLICIES',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1)),

                          menuContainer(
                            context,
                            menus: state.policiesMenus,
                            onTap: (menu) {
                              if (menu.title == 'Legal & Policies') {
                                context.push(AppRoutes.legalpolicies);
                              }
                            },
                          ),

                          SizedBox(height: context.hp(2)),

                          Text(
                            'SUPPORT',
                            style: TextStyle(
                              fontSize: context.sp(14),
                              fontWeight: FontWeight.bold,
                              color: context.appTheme.black,
                            ),
                          ),

                          SizedBox(height: context.hp(1)),

                          menuContainer(
                            context,
                            menus: state.supportMenus,
                            onTap: (menu) {
                              if (menu.title == 'Return History') {
                                context.push(AppRoutes.returnHistory);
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

                          SizedBox(height: context.hp(2)),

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
