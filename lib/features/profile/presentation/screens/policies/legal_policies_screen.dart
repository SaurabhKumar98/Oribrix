import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';

class LegalPoliciesScreen extends StatelessWidget {
  const LegalPoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appTheme.background,
      appBar: AppAppBar(title: 'Legal & Policies'),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(context.wp(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context),

            SizedBox(height: context.hp(3)),

            Text(
              'POLICIES',
              style: TextStyle(
                fontSize: context.sp(13),
                fontWeight: FontWeight.bold,
                color: context.appTheme.black,
                letterSpacing: 1.2,
              ),
            ),

            SizedBox(height: context.hp(1.5)),

            _policyTile(
              context,
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              iconColor: const Color(0xFF2563EB),
              iconBackground: const Color(0xFFEFF6FF),
              onTap: () {
                context.push(AppRoutes.privacyPolicy);
              },
            ),

            SizedBox(height: context.hp(1.2)),

            _policyTile(
              context,
              icon: Icons.description_outlined,
              title: 'Terms & Conditions',
              iconColor: const Color(0xFF7C3AED),
              iconBackground: const Color(0xFFF5F3FF),
              onTap: () {
                context.push(AppRoutes.termsAndConditions);
              },
            ),

            SizedBox(height: context.hp(1.2)),

            _policyTile(
              context,
              icon: Icons.assignment_return_outlined,
              title: 'Return & Refund Policy',
              iconColor: const Color(0xFFEA580C),
              iconBackground: const Color(0xFFFFF7ED),
              onTap: () {
                context.push(AppRoutes.returnAndRefundPolicy);
              },
            ),

            SizedBox(height: context.hp(1.2)),

            _policyTile(
              context,
              icon: Icons.local_shipping_outlined,
              title: 'Shipping Policy',
              iconColor: const Color(0xFF059669),
              iconBackground: const Color(0xFFECFDF5),
              onTap: () {
                context.push(AppRoutes.shippingPolicy);
              },
            ),

            SizedBox(height: context.hp(1.2)),

            _policyTile(
              context,
              icon: Icons.cancel_outlined,
              title: 'Cancellation Policy',
              iconColor: const Color(0xFFDC2626),
              iconBackground: const Color(0xFFFEF2F2),
              onTap: () {
                context.push(AppRoutes.cancellationPolicy);
              },
            ),

            SizedBox(height: context.hp(4)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(5)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appTheme.primary,
            context.appTheme.primary.withValues(alpha: 0.75),
          ],
        ),
        borderRadius: BorderRadius.circular(context.radius(24)),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 6),
            color: context.appTheme.primary.withValues(alpha: 0.20),
            blurRadius: 16,
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: context.wp(14),
            height: context.wp(14),
            decoration: BoxDecoration(
              color: context.appTheme.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(context.radius(15)),
              border: Border.all(
                color: context.appTheme.white.withValues(alpha: 0.25),
              ),
            ),
            child: Icon(
              Icons.policy_rounded,
              size: context.sp(28),
              color: context.appTheme.white,
            ),
          ),

          SizedBox(width: context.wp(4)),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Legal & Policies',
                  style: TextStyle(
                    fontSize: context.sp(19),
                    fontWeight: FontWeight.w800,
                    color: context.appTheme.white,
                  ),
                ),

                SizedBox(height: context.hp(0.5)),

                Text(
                  'Everything you need to know about your privacy, orders and services.',
                  style: TextStyle(
                    fontSize: context.sp(12.5),
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    color: context.appTheme.white.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _policyTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color iconColor,
    required Color iconBackground,
    required VoidCallback onTap,
  }) {
    return Material(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(18)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radius(18)),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(4),
            vertical: context.hp(1.7),
          ),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(18)),
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 2),
                color: context.appTheme.shadow,
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: context.wp(12),
                height: context.wp(12),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(context.radius(13)),
                ),
                child: Icon(icon, size: context.sp(22), color: iconColor),
              ),

              SizedBox(width: context.wp(4)),

              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: context.sp(14.5),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.textPrimary,
                  ),
                ),
              ),

              Container(
                width: context.wp(8),
                height: context.wp(8),
                decoration: BoxDecoration(
                  color: context.appTheme.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: context.sp(12),
                  color: context.appTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
