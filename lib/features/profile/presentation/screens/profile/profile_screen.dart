import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_colors.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/widget/app_logo.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/info_tile.dart';
import 'package:housizy/features/profile/presentation/widgets/logout/logout_bottomsheet.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/menu_container.dart';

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
        if (state.profile == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final profile = state.profile!;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.wp(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          color: const Color(0xFF111111),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(2)),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: context.wp(5),
                      vertical: context.hp(3),
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white,

                      borderRadius: BorderRadius.circular(context.radius(32)),

                      border: Border.all(
                        color: const Color(0xFFEAEAEA),
                        width: 1.5,
                      ),

                      // boxShadow: [
                      //   BoxShadow(
                      //     color: Colors.black.withValues(alpha: 0.03),
                      //     blurRadius: 18,
                      //     offset: const Offset(0, 8),
                      //   ),
                      // ],
                    ),

                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              padding: EdgeInsets.all(context.wp(1)),

                              decoration: BoxDecoration(
                                shape: BoxShape.circle,

                                border: Border.all(
                                  color: const Color(0xFFEAEAEA),
                                  width: 2,
                                ),
                              ),

                              child: CircleAvatar(
                                radius: context.wp(14),
                                backgroundImage: AssetImage(profile.image),
                              ),
                            ),

                            Positioned(
                              bottom: 0,
                              right: 0,

                              child: Container(
                                padding: EdgeInsets.all(context.wp(2.2)),

                                decoration: BoxDecoration(
                                  color: const Color(0xFF12A8F4),
                                  shape: BoxShape.circle,

                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),

                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.08,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),

                                child: Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: context.sp(16),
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
                            color: const Color(0xFF111111),
                            letterSpacing: -0.4,
                          ),
                        ),

                        // SizedBox(height: context.hp(0.7)),

                        // Text(
                        //   profile.username,
                        //   style: TextStyle(
                        //     fontSize: context.sp(14),
                        //     fontWeight: FontWeight.w500,
                        //     color: const Color(0xFF8A8A8A),
                        //   ),
                        // ),
                        SizedBox(height: context.hp(2.2)),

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
                                color: const Color(0xFFFFF4EC),

                                borderRadius: BorderRadius.circular(
                                  context.radius(40),
                                ),

                                border: Border.all(
                                  color: const Color(0xFFFFDFC2),
                                ),
                              ),

                              child: Row(
                                mainAxisSize: MainAxisSize.min,

                                children: [
                                  Icon(
                                    Icons.workspace_premium_rounded,
                                    color: const Color(0xFFFF8A00),
                                    size: context.sp(17),
                                  ),

                                  SizedBox(width: context.wp(1.5)),

                                  Text(
                                    profile.tier,
                                    style: TextStyle(
                                      color: const Color(0xFFFF8A00),
                                      fontWeight: FontWeight.w700,
                                      fontSize: context.sp(13.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),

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
                                  color: const Color(0xFFCFF3D6),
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

                        // SizedBox(height: context.hp(2.5)),

                        // Text(
                        //   profile.description,
                        //   textAlign: TextAlign.center,

                        //   style: TextStyle(
                        //     fontSize: context.sp(14),
                        //     height: 1.6,
                        //     color: const Color(0xFF6F6F6F),
                        //     fontWeight: FontWeight.w500,
                        //   ),
                        // ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  Text(
                    'INFORMATION',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: context.hp(1.5)),

                  Column(
                    children: [
                      infoTile(
                        context,
                        icon: Icons.email_outlined,
                        title: 'E-mail',
                        value: 'ramesh@acme.in',
                        valueColor: AppColors.primary,
                      ),

                      SizedBox(height: context.hp(1.2)),

                      infoTile(
                        context,
                        icon: Icons.phone_outlined,
                        title: 'Phone',
                        value: '+91 98xxxxxx12',
                      ),
                    ],
                  ),

                  SizedBox(height: context.hp(1.2)),

                  Text(
                    'WORKSPACE',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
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
                      color: Colors.black,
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

                      if (menu.title == 'GST, billing & payment methods') {
                        context.push(AppRoutes.gstBilling);
                      }

                      if (menu.title == 'Refer & Earn') {
                        context.push(AppRoutes.referEarn);
                      }
                    },
                  ),

                  SizedBox(height: context.hp(3)),

                  Text(
                    'SUPPORT',
                    style: TextStyle(
                      fontSize: context.sp(14),
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),

                  SizedBox(height: context.hp(1.5)),

                  menuContainer(
                    context,
                    menus: state.supportMenus,
                    onTap: (menu) {
                      if (menu.title == 'Return / issue / damage claim') {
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
        );
      },
    );
  }
}
