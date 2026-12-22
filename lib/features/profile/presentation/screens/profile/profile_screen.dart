import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/shared/cubits/session/session_service.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/profile/domain/models/profile/profile_model.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/open_rfq_banner.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_event.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_state.dart';
import 'package:housizy/features/profile/presentation/widgets/logout/delete_account_sheet.dart';
import 'package:housizy/features/profile/presentation/widgets/logout/logout_bottomsheet.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/edit_profile_dialog.dart';
import 'package:housizy/features/profile/presentation/widgets/profile/profile_image_picker_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

const String _headerBackground = 'assets/images/profile_header_bg.jpg';

/// Keeps the last profile rows above the floating bottom navigation.
double _navClearance(BuildContext context) {
  final safe = MediaQuery.paddingOf(context).bottom;
  final barHeight =
      context.hp(0.8) * 4 + context.wp(6) + context.hp(0.4) + context.sp(12);
  return safe + context.hp(1) + barHeight + context.hp(2);
}

Future<bool> _hasOpenQuotation() async {
  try {
    final history = await sl<RfqRepository>().getRFQHistory(page: 1, limit: 50);
    return history.rfqs.any((rfq) => rfq.blocksNewRequest);
  } catch (_) {
    return false;
  }
}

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

  Future<void> _openWhatsApp(BuildContext context) async {
    const phoneNumber = '919044442306';
    const name = 'Oribrix Support';

    final message = Uri.encodeComponent(
      'Hi $name, I need help regarding my order.',
    );

    final whatsappUrl = Uri.parse('https://wa.me/$phoneNumber?text=$message');

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      AppToast.error(context, 'WhatsApp is not installed');
    }
  }

  Future<void> _openDeleteAccount(BuildContext context) async {
    final confirmed = await showDeleteAccountSheet(context);
    if (!confirmed || !context.mounted) return;
    try {
      await sl<SessionService>().clearUserSession();
    } catch (_) {}
    if (!context.mounted) return;
    sl<CartSummaryCubit>().reset();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final theme = context.appTheme;

        if (state.isLoading && state.profile == null) {
          return Scaffold(
            backgroundColor: theme.background,
            body: const SafeArea(child: _ProfileSkeleton()),
          );
        }

        final profile =
            state.profile ??
            const ProfileModel(
              name: 'Not found',
              photo: '',
              email: 'Not Found',
              mobile: 'Not Found',
            );

        return Scaffold(
          backgroundColor: theme.background,
          body: RefreshIndicator(
            color: theme.primary,
            backgroundColor: theme.background,
            onRefresh: () async {
              final bloc = context.read<ProfileBloc>();
              bloc.add(const ProfileInitialLoaded(isRefresh: true));
              await bloc.stream.firstWhere((s) => !s.isLoading);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileHeader(profile: profile),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: context.hp(2)),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickAction(
                                icon: Icons.inventory_2_outlined,
                                label: 'Your orders',
                                onTap: () {
                                  context.read<DashboardCubit>().changeTab(2);
                                },
                              ),
                            ),
                            SizedBox(width: context.wp(3)),
                            Expanded(
                              child: _QuickAction(
                                icon: Icons.card_giftcard_rounded,
                                label: 'Refer & earn',
                                onTap: () => context.push(AppRoutes.referEarn),
                              ),
                            ),
                            SizedBox(width: context.wp(3)),
                            Expanded(
                              child: _QuickAction(
                                icon: Icons.support_agent_rounded,
                                label: 'Need help?',
                                onTap: () => _openWhatsApp(context),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: context.hp(2.2)),
                        _MenuCard(
                          title: 'Work space',
                          menus: state.businessMenus,
                          onTap: (menu) async {
                            if (menu.title == 'Projects & sites') {
                              context.push(AppRoutes.projectsAndSites);
                            }

                            if (menu.title == 'Team & approvals') {
                              context.push(AppRoutes.teamAndApprovals);
                            }

                            if (menu.title == 'Request a Quote (RFQ)') {
                              final open = await _hasOpenQuotation();
                              if (!context.mounted) return;
                              if (open) {
                                AppToast.error(context, OpenRfqBanner.message);
                                return;
                              }
                              context.push(AppRoutes.rfq);
                            }
                            if (menu.title == 'RFQ History') {
                              context.push(AppRoutes.rfqHistory);
                            }
                            if (menu.title == 'RMC') {
                              context.push(AppRoutes.rmcListings);
                            }
                            if (menu.title == 'RMC History') {
                              context.push(AppRoutes.rmcRequests);
                            }
                          },
                        ),
                        SizedBox(height: context.hp(2)),
                        _MenuCard(
                          title: 'Your information',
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

                            if (menu.title == 'Return History') {
                              context.push(AppRoutes.returnHistory);
                            }
                          },
                        ),
                        SizedBox(height: context.hp(2)),
                        _MenuCard(
                          title: 'Policies',
                          menus: state.policiesMenus,
                          onTap: (menu) {
                            if (menu.title == 'Legal & Policies') {
                              context.push(AppRoutes.legalpolicies);
                            }
                          },
                        ),
                        SizedBox(height: context.hp(2)),
                        _MenuCard(
                          menus: state.logoutMenu,
                          destructive: true,
                          onTap: (menu) {
                            if (menu.title == 'Delete Account') {
                              _openDeleteAccount(context);
                            }

                            if (menu.title == 'Logout') {
                              showLogoutBottomsheet(context);
                            }
                          },
                        ),
                        SizedBox(height: context.hp(2.5)),
                        Center(
                          child: Text(
                            'ORIBRIX v1.0.0',
                            style: TextStyle(
                              fontSize: context.sp(11),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                              color: theme.textSecondary.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                        SizedBox(height: _navClearance(context)),
                      ],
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

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: theme.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radius(16)),
          side: BorderSide(color: theme.border, width: 0.8),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: context.hp(1.8),
              horizontal: context.wp(1.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: context.wp(12),
                  height: context.wp(12),
                  decoration: BoxDecoration(
                    color: theme.navy.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: context.sp(24), color: theme.navy),
                ),
                SizedBox(height: context.hp(1)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w700,
                    color: theme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final String? title;
  final List<dynamic> menus;
  final void Function(dynamic menu) onTap;
  final bool destructive;

  const _MenuCard({
    this.title,
    required this.menus,
    required this.onTap,
    this.destructive = false,
  });

  static IconData _iconFor(String rawTitle) {
    final t = rawTitle.toLowerCase();

    if (t.contains('project') || t.contains('site')) {
      return Icons.apartment_rounded;
    }
    if (t.contains('team') || t.contains('approval')) {
      return Icons.groups_rounded;
    }
    if (t.contains('quote') || t.contains('rfq')) {
      return Icons.request_quote_outlined;
    }
    if (t.contains('address') || t.contains('pincode')) {
      return Icons.location_on_outlined;
    }
    if (t.contains('gst') || t.contains('billing')) {
      return Icons.receipt_long_outlined;
    }
    if (t.contains('refer')) {
      return Icons.card_giftcard_rounded;
    }
    if (t.contains('voucher') || t.contains('coupon')) {
      return Icons.local_offer_outlined;
    }
    if (t.contains('legal') || t.contains('polic')) {
      return Icons.policy_outlined;
    }
    if (t.contains('return')) {
      return Icons.assignment_return_outlined;
    }
    if (t.contains('help') || t.contains('support') || t.contains('whatsapp')) {
      return Icons.support_agent_rounded;
    }
    if (t.contains('delete') && t.contains('account')) {
      return Icons.delete_outline_rounded;
    }
    if (t.contains('logout')) {
      return Icons.logout_rounded;
    }

    return Icons.arrow_circle_right_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;

    if (menus.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(context.radius(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: theme.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radius(18)),
          side: BorderSide(color: theme.border, width: 0.8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(1.8),
                  context.wp(4),
                  context.hp(1.2),
                ),
                child: Text(
                  title!,
                  style: TextStyle(
                    fontSize: context.sp(16),
                    fontWeight: FontWeight.w800,
                    color: theme.textPrimary,
                  ),
                ),
              ),
              Divider(height: 1, thickness: 0.8, color: theme.border),
            ],
            for (int i = 0; i < menus.length; i++) ...[
              _row(context, menus[i]),
              if (i != menus.length - 1)
                Divider(
                  height: 1,
                  thickness: 0.8,
                  indent: context.wp(16),
                  color: theme.border,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, dynamic menu) {
    final theme = context.appTheme;
    final String menuTitle = menu.title.toString();
    final Color accent = destructive ? theme.error : theme.navy;

    return InkWell(
      onTap: () => onTap(menu),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(4),
          vertical: context.hp(1.5),
        ),
        child: Row(
          children: [
            Container(
              width: context.wp(9.5),
              height: context.wp(9.5),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.radius(11)),
              ),
              child: Icon(
                _iconFor(menuTitle),
                size: context.sp(19),
                color: accent,
              ),
            ),
            SizedBox(width: context.wp(3.5)),
            Expanded(
              child: Text(
                menuTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  color: destructive ? theme.error : theme.textPrimary,
                ),
              ),
            ),
            if (!destructive)
              Icon(
                Icons.chevron_right_rounded,
                size: context.sp(22),
                color: theme.textSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final ProfileModel profile;
  const _ProfileHeader({required this.profile});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final topInset = MediaQuery.of(context).padding.top;
    final avatar = context.wp(16);

    final hasEmail =
        profile.email.trim().isNotEmpty &&
        profile.email.trim().toLowerCase() != 'not found';

    final hasPhoto = profile.photo.isNotEmpty;
    final initial = profile.name.trim().isNotEmpty
        ? profile.name.trim()[0].toUpperCase()
        : 'U';

    final Widget fallbackBackground = Image.asset(
      _headerBackground,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color.lerp(theme.navy, Colors.black, 0.38)!, theme.navy],
          ),
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(context.radius(28)),
        ),
        child: SizedBox(
          width: double.infinity,
          height: topInset + context.hp(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: hasPhoto
                    ? AppCachedImage(
                        imageUrl: profile.photo,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      )
                    : fallbackBackground,
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0.05),
                        Colors.black.withValues(alpha: 0.8),
                      ],
                      stops: const [0, 0.45, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  topInset + context.hp(1.2),
                  context.wp(4),
                  context.hp(2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // _HeaderCircleButton(
                        //   icon: Icons.arrow_back_rounded,
                        //   onTap: () {
                        //     if (context.canPop()) {
                        //       context.pop();
                        //     } else {
                        //       context.read<DashboardCubit>().changeTab(0);
                        //     }
                        //   },
                        // ),
                        // Expanded(
                        //   child: Text(
                        //     'My Account',
                        //     textAlign: TextAlign.center,
                        //     style: TextStyle(
                        //       fontSize: context.sp(15),
                        //       fontWeight: FontWeight.w700,
                        //       color: Colors.white,
                        //     ),
                        //   ),
                        // ),
                        // _HeaderCircleButton(
                        //   icon: Icons.notifications_none_rounded,
                        //   onTap: () {},
                        // ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (!hasPhoto) ...[
                          GestureDetector(
                            onTap: () =>
                                showProfileImageDialog(context, profile.photo),
                            child: Container(
                              width: avatar,
                              height: avatar,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.navy,
                                borderRadius: BorderRadius.circular(
                                  context.radius(14),
                                ),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                initial,
                                style: TextStyle(
                                  fontSize: context.sp(26),
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: context.wp(3.5)),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                profile.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.sp(20),
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: context.hp(0.3)),
                              Text(
                                profile.mobile,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: context.sp(12.5),
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.3,
                                  color: Colors.white.withValues(alpha: 0.88),
                                ),
                              ),
                              if (hasEmail)
                                Text(
                                  profile.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: context.sp(11),
                                    color: Colors.white.withValues(alpha: 0.75),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(width: context.wp(2)),
                        if (hasPhoto) ...[
                          _HeaderCircleButton(
                            icon: Icons.camera_alt_rounded,
                            onTap: () =>
                                showProfileImageDialog(context, profile.photo),
                          ),
                          SizedBox(width: context.wp(2)),
                        ],
                        GestureDetector(
                          onTap: () {
                            openEditProfileScreen(
                              context,
                              name: profile.name,
                              email: profile.email,
                              mobile: profile.mobile,
                              photo: profile.photo,
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(3.2),
                              vertical: context.hp(0.9),
                            ),
                            decoration: BoxDecoration(
                              color: theme.navy,
                              borderRadius: BorderRadius.circular(
                                context.radius(20),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.edit_rounded,
                                  size: context.sp(12),
                                  color: Colors.white,
                                ),
                                SizedBox(width: context.wp(1.2)),
                                Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontSize: context.sp(11.5),
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = context.wp(10);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: context.sp(19), color: Colors.black87),
      ),
    );
  }
}

class _ProfileSkeleton extends StatefulWidget {
  const _ProfileSkeleton();

  @override
  State<_ProfileSkeleton> createState() => _ProfileSkeletonState();
}

class _ProfileSkeletonState extends State<_ProfileSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _box(BuildContext context, double h, {double r = 22}) {
    return Container(
      height: h,
      width: double.infinity,
      margin: EdgeInsets.only(bottom: context.hp(2)),
      decoration: BoxDecoration(
        color: context.appTheme.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Padding(
        padding: EdgeInsets.all(context.wp(4)),
        child: Column(
          children: [
            _box(context, context.hp(26), r: 28),
            Row(
              children: [
                Expanded(child: _box(context, context.hp(11), r: 16)),
                SizedBox(width: context.wp(3)),
                Expanded(child: _box(context, context.hp(11), r: 16)),
                SizedBox(width: context.wp(3)),
                Expanded(child: _box(context, context.hp(11), r: 16)),
              ],
            ),
            _box(context, context.hp(18), r: 18),
            _box(context, context.hp(18), r: 18),
          ],
        ),
      ),
    );
  }
}
