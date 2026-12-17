import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/navigator_key.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:housizy/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:housizy/features/auth/presentation/screens/login_screen.dart';
import 'package:housizy/features/auth/presentation/screens/otp_screen.dart';
import 'package:housizy/features/auth/presentation/screens/signup_screen.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/screeens/cart_offers_screen.dart';
import 'package:housizy/features/cart/presentation/screeens/cart_screen.dart';
import 'package:housizy/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:housizy/features/dashboard/screens/dashboard_screen.dart';
import 'package:housizy/features/discover/presentation/screens/discover_products/discover_products_screen.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/brand_wise_products_screen.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/product_details_screen.dart';
import 'package:housizy/features/discover/presentation/screens/product_details/product_reviews_screen.dart';
import 'package:housizy/features/home/presentation/screens/notifications/notifications_screen.dart';
import 'package:housizy/features/orders/presentation/screens/orders/order_details_screen.dart';
import 'package:housizy/features/orders/presentation/screens/reorder_history/reorder_history_screen.dart';
import 'package:housizy/features/onboarding/screens/onboarding_screen.dart';
import 'package:housizy/features/orders/presentation/screens/delivered/delivered_order_screen.dart';
import 'package:housizy/features/orders/presentation/screens/track/order_tracking_screen.dart';
import 'package:housizy/features/payment/presentation/screens/order_placed_screen.dart';
import 'package:housizy/features/profile/domain/models/addresses_pincodes/add_address_prefill.dart';
import 'package:housizy/features/profile/presentation/screens/addresses_pincodes/add_address_screen.dart';
import 'package:housizy/features/profile/presentation/screens/addresses_pincodes/address_pincodes_screen.dart';
import 'package:housizy/features/profile/presentation/screens/claim_voucher/claim_voucher_screen.dart';
import 'package:housizy/features/profile/presentation/screens/gst/add_gst_details_screen.dart';
import 'package:housizy/features/profile/presentation/screens/gst/gst_billing_screen.dart';
import 'package:housizy/features/profile/presentation/screens/policies/cancellation_policy/cancellation_policy_screen.dart';
import 'package:housizy/features/profile/presentation/screens/policies/legal_policies_screen.dart';
import 'package:housizy/features/profile/presentation/screens/policies/privacy_policy/privacy_policy_screen.dart';
import 'package:housizy/features/profile/presentation/screens/policies/return_refund_policy/return_and_refund_policy_screen.dart';
import 'package:housizy/features/profile/presentation/screens/policies/shipping_policy/shipping_policy_screen.dart';
import 'package:housizy/features/profile/presentation/screens/policies/terms_and_conditions/terms_and_conditions_screen.dart';
import 'package:housizy/features/profile/presentation/screens/project_sites/projects_and_sites_screen.dart';
import 'package:housizy/features/profile/presentation/screens/refer_earn/refer_earn_screen.dart';
import 'package:housizy/features/profile/domain/models/return_claim/return_history_response_model.dart';
import 'package:housizy/features/profile/presentation/screens/return_claim/return_claim_history_screen.dart';
import 'package:housizy/features/profile/presentation/screens/return_claim/return_claim_screen.dart';
import 'package:housizy/features/profile/presentation/screens/return_claim/return_details_screen.dart';
import 'package:housizy/features/rmc/presentation/screens/rmc_listings_screen.dart';
import 'package:housizy/features/rmc/presentation/screens/rmc_quote_screen.dart';
import 'package:housizy/features/rmc/presentation/screens/rmc_requests_screen.dart';
import 'package:housizy/features/profile/presentation/screens/rfq/request_quote_screen.dart';
import 'package:housizy/features/profile/presentation/screens/rfq/rfq_detail_screen.dart';
import 'package:housizy/features/profile/presentation/screens/rfq/rfq_history_screen.dart';
import 'package:housizy/features/profile/presentation/screens/team_approvals/team_and_approvals_screen.dart';
import 'package:housizy/features/search/presentation/screens/search_screen.dart';
import 'package:housizy/features/setup_account/presentation/screens/setup_account_screen.dart';
import 'package:housizy/features/splash/presentation/screens/splash_video_screen.dart';
import 'package:housizy/features/splash/presentation/splash_screen.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    navigatorKey: navigatorKey,
    initialLocation: AppRoutes.splashVideo,

    routes: [
      GoRoute(
        path: AppRoutes.splashVideo,
        name: AppRoutes.splashVideoName,
        builder: (context, state) {
          return const SplashAnimationScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) {
          return const SplashScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        builder: (context, state) {
          return const OnboardingScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => sl<LoginBloc>(),
            child: const LoginScreen(),
          );
        },
      ),

      // GoRoute(
      //   path: AppRoutes.forgotPassword,
      //   name: AppRoutes.forgotPasswordName,
      //   builder: (context, state) {
      //     return BlocProvider(
      //       create: (_) => sl<ForgotPasswordBloc>(),
      //       child: const ForgotPasswordScreen(),
      //     );
      //   },
      // ),
      GoRoute(
        path: AppRoutes.signup,
        name: AppRoutes.signupName,
        builder: (context, state) {
          return BlocProvider(
            create: (_) => sl<SignupBloc>(),
            child: const SignupScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.otp,
        name: AppRoutes.otpName,
        builder: (context, state) {
          final phone = state.extra as String? ?? '';

          return BlocProvider(
            create: (_) => sl<OtpBloc>(),
            child: OtpScreen(identifier: phone),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.setupAccount,
        name: AppRoutes.setupAccountName,
        builder: (_, state) => const SetupAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        builder: (context, state) {
          final index = state.extra as int? ?? 0;

          return BlocProvider(
            create: (_) => DashboardCubit(),
            child: DashboardScreen(initialIndex: index),
          );
        },
      ),

      GoRoute(
        path: AppRoutes.projectsAndSites,
        name: AppRoutes.projectsAndSitesName,
        builder: (context, state) {
          return const ProjectsAndSitesScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.teamAndApprovals,
        name: AppRoutes.teamAndApprovalsName,
        builder: (context, state) {
          return const TeamAndApprovalsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.rfq,
        name: AppRoutes.rfqName,
        builder: (context, state) {
          return const RfqScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.rfqHistory,
        name: AppRoutes.rfqHistoryName,
        builder: (context, state) {
          return const RfqHistoryScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.rfqDetail,
        name: AppRoutes.rfqDetailName,
        builder: (context, state) {
          final id = state.extra?.toString() ?? '';
          return RfqDetailScreen(rfqId: id);
        },
      ),

      GoRoute(
        path: AppRoutes.addressPincodes,
        name: AppRoutes.addressPincodesName,
        builder: (context, state) {
          return const AddressPincodesScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.addAddress,
        name: AppRoutes.addAddressName,
        builder: (context, state) {
          final prefill = state.extra is AddAddressPrefill
              ? state.extra as AddAddressPrefill
              : null;
          return AddAddressScreen(prefill: prefill);
        },
      ),
      GoRoute(
        path: AppRoutes.gstBilling,
        name: AppRoutes.gstBillingName,
        builder: (context, state) {
          return const GstBillingScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.addGSTDetails,
        name: AppRoutes.addGSTDetailsName,
        builder: (context, state) {
          return const AddGstDetailsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.referEarn,
        name: AppRoutes.referEarnName,
        builder: (context, state) {
          return const ReferEarnScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.claimVoucher,
        name: AppRoutes.claimVoucherName,
        builder: (context, state) => const ClaimVoucherScreen(),
      ),
      GoRoute(
        path: AppRoutes.returnClaim,
        name: 'returnClaim',
        builder: (context, state) {
          final extra = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : <String, dynamic>{};

          return ReturnClaimScreen(
            orderId: extra['orderId']?.toString() ?? '',
            itemId: extra['itemId']?.toString() ?? '',
            vendorProductId: extra['vendorProductId']?.toString() ?? '',
            productId: extra['productId']?.toString() ?? '',
            productName: extra['productName']?.toString() ?? '',
            productImage: extra['productImage']?.toString() ?? '',
            quantity: extra['quantity'] is num
                ? (extra['quantity'] as num).toInt()
                : int.tryParse('${extra['quantity']}') ?? 0,
            itemPrice: extra['itemPrice'] is num
                ? (extra['itemPrice'] as num).toDouble()
                : double.tryParse('${extra['itemPrice']}') ?? 0,
            itemTotalAmount: extra['itemTotalAmount'] is num
                ? (extra['itemTotalAmount'] as num).toDouble()
                : double.tryParse('${extra['itemTotalAmount']}') ?? 0,
            refundAmount: extra['refundAmount'] is num
                ? (extra['refundAmount'] as num).toDouble()
                : double.tryParse('${extra['refundAmount']}') ?? 0,
          );
        },
      ),

      GoRoute(
        path: AppRoutes.orderTracking,
        name: AppRoutes.orderTrackingName,
        builder: (context, state) {
          final orderId = state.extra as String? ?? '';
          return OrderTrackingScreen(orderId: orderId);
        },
      ),

      GoRoute(
        path: AppRoutes.deliveredOrder,
        name: AppRoutes.deliveredOrderName,
        builder: (context, state) {
          final orderId = state.extra as String? ?? '';
          return DeliveredOrderScreen(orderId: orderId);
        },
      ),

      GoRoute(
        path: AppRoutes.discoverProducts,
        name: AppRoutes.discoverProductsName,
        builder: (context, state) {
          final data = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : <String, dynamic>{};

          return DiscoverProductsScreen(
            categoryId: data['categoryId']?.toString() ?? '',
            category: data['title']?.toString() ?? '',
            image: data['image']?.toString() ?? '',
          );
        },
      ),

      GoRoute(
        path: AppRoutes.productDetails,
        builder: (context, state) {
          final extra = state.extra;
          final productId = extra is Map
              ? extra['productId']?.toString() ?? ''
              : extra?.toString() ?? '';
          return ProductDetailsScreen(productId: productId);
        },
      ),

      GoRoute(
        path: AppRoutes.reorderHistory,
        name: AppRoutes.reorderHistoryName,
        builder: (context, state) {
          return const ReorderHistoryScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.notifications,
        name: AppRoutes.notificationsName,
        builder: (context, state) {
          return const NotificationsScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.cart,
        name: AppRoutes.cartName,
        builder: (context, state) {
          final extra = state.extra;
          if (extra is Map) {
            final rawId = extra['rfqId']?.toString().trim() ?? '';
            final back = extra['isBackButton'];
            return CartScreen(
              isBackButton: back is bool ? back : true,
              rfqId: rawId.isEmpty ? null : rawId,
            );
          }
          return CartScreen(isBackButton: extra is bool ? extra : true);
        },
      ),
      GoRoute(
        path: AppRoutes.cartOffers,
        builder: (context, state) {
          final bloc = state.extra as CartBloc;

          return BlocProvider.value(
            value: bloc,
            child: const CartOffersScreen(),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.orderDetails,
        name: AppRoutes.orderDetailsName,
        builder: (context, state) {
          final extra = state.extra as String;
          return OrderDetailsScreen(orderId: extra);
        },
      ),
      GoRoute(
        path: AppRoutes.orderPlaced,
        name: AppRoutes.orderPlacedName,
        builder: (context, state) {
          return OrderPlacedScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.returnHistory,
        name: AppRoutes.returnHistoryName,
        builder: (context, state) {
          return const ReturnHistoryScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.returnDetails,
        name: AppRoutes.returnDetailsName,
        builder: (context, state) {
          final item = state.extra is ReturnHistoryModel
              ? state.extra as ReturnHistoryModel
              : null;

          if (item == null) {
            return const ReturnHistoryScreen();
          }

          return ReturnDetailsScreen(item: item);
        },
      ),

      GoRoute(
        path: AppRoutes.productReviews,
        name: AppRoutes.productReviewsName,
        builder: (context, state) {
          final productId = state.extra as String;

          return ProductReviewsScreen(productId: productId);
        },
      ),

      GoRoute(
        path: AppRoutes.legalpolicies,
        name: AppRoutes.legalpoliciesName,
        builder: (context, state) {
          return LegalPoliciesScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.privacyPolicy,
        name: AppRoutes.privacyPolicyName,
        builder: (context, state) {
          return PrivacyPolicyScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.returnAndRefundPolicy,
        name: AppRoutes.returnAndRefundPolicyName,
        builder: (context, state) {
          return const ReturnAndRefundPolicyScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.shippingPolicy,
        name: AppRoutes.shippingPolicyName,
        builder: (context, state) {
          return const ShippingPolicyScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.cancellationPolicy,
        name: AppRoutes.cancellationPolicyName,
        builder: (context, state) {
          return const CancellationPolicyScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.termsAndConditions,
        name: AppRoutes.termsAndConditionsName,
        builder: (context, state) {
          return const TermsAndConditionsScreen();
        },
      ),

      GoRoute(
        path: AppRoutes.brandWiseProducts,
        name: AppRoutes.brandWiseProductsName,
        builder: (context, state) {
          final extra = state.extra is Map
              ? Map<String, dynamic>.from(state.extra as Map)
              : <String, dynamic>{};

          return BrandWiseProductsScreen(
            brandId: extra['brandId']?.toString() ?? '',
            brandName: extra['brandName']?.toString() ?? '',
          );
        },
      ),

      GoRoute(
        path: AppRoutes.search,
        name: AppRoutes.searchName,
        builder: (context, state) {
          return const SearchScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.rmcListings,
        name: AppRoutes.rmcListingsName,
        builder: (context, state) {
          return const RmcListingsScreen();
        },
      ),
      GoRoute(
        path: AppRoutes.rmcQuote,
        name: AppRoutes.rmcQuoteName,
        builder: (context, state) {
          final id = state.extra?.toString() ?? '';
          return RmcQuoteScreen(listingId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.rmcRequests,
        name: AppRoutes.rmcRequestsName,
        builder: (context, state) {
          final leadId = state.extra?.toString();
          return RmcRequestsScreen(
            highlightLeadId: leadId == null || leadId.isEmpty ? null : leadId,
          );
        },
      ),
    ],
  );
}
