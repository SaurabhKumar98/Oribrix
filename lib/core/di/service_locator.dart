import 'package:get_it/get_it.dart';
import 'package:housizy/core/network/api_client.dart';
import 'package:housizy/core/network/network_client.dart';
import 'package:housizy/core/session/session_manager.dart';
import 'package:housizy/core/shared/cubits/session/session_service.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource.dart';
import 'package:housizy/features/auth/domain/datasource/auth_remote_datasource_impl.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository.dart';
import 'package:housizy/features/auth/domain/repository/auth_repository_impl.dart';
import 'package:housizy/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/otp/otp_bloc.dart';
import 'package:housizy/features/auth/presentation/bloc/signup/signup_bloc.dart';
import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource.dart';
import 'package:housizy/features/cart/domain/datasource/cart_remote_datasource_impl.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository.dart';
import 'package:housizy/features/cart/domain/repository/cart_repository_impl.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource.dart';
import 'package:housizy/features/discover/domain/datasource/discover/discover_remote_datasource_impl.dart';
import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource.dart';
import 'package:housizy/features/discover/domain/datasource/discover_products/discover_products_remote_datasource_impl.dart';
import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource.dart';
import 'package:housizy/features/discover/domain/datasource/product_details/product_details_remote_datasource_impl.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository.dart';
import 'package:housizy/features/discover/domain/repository/discover/discover_repository_impl.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository_impl.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository.dart';
import 'package:housizy/features/discover/domain/repository/product_details/product_details_repository_impl.dart';
import 'package:housizy/features/discover/presentation/bloc/discover/discover_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/home/domain/datasource/home/home_remote_datasource.dart';
import 'package:housizy/features/home/domain/datasource/home/home_remote_datasource_impl.dart';
import 'package:housizy/features/home/domain/datasource/notifications/notifications_remote_datasource.dart';
import 'package:housizy/features/home/domain/datasource/notifications/notifications_remote_datasource_impl.dart';
import 'package:housizy/features/orders/domain/datasource/reorder_history/reorder_history_remote_datasource.dart';
import 'package:housizy/features/orders/domain/datasource/reorder_history/reorder_history_remote_datasource_impl.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository.dart';
import 'package:housizy/features/home/domain/repository/home/home_repository_impl.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository_impl.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository.dart';
import 'package:housizy/features/orders/domain/repository/reorder_history/reorder_history_repository_impl.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/reorder_history/reorder_history_bloc.dart';
import 'package:housizy/features/orders/domain/datasource/delivered/delivered_order_remote_datasource.dart';
import 'package:housizy/features/orders/domain/datasource/delivered/delivered_order_remote_datasource_impl.dart';
import 'package:housizy/features/orders/domain/datasource/orders/orders_remote_datasource.dart';
import 'package:housizy/features/orders/domain/datasource/orders/orders_remote_datasource_impl.dart';
import 'package:housizy/features/orders/domain/datasource/track/tracking_remote_datasource.dart';
import 'package:housizy/features/orders/domain/datasource/track/tracking_remote_datasource_impl.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository.dart';
import 'package:housizy/features/orders/domain/repository/delivered/delivered_order_repository_impl.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository.dart';
import 'package:housizy/features/orders/domain/repository/orders/orders_repository_impl.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository.dart';
import 'package:housizy/features/orders/domain/repository/track/tracking_repository_impl.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/orders/orders_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/track/tracking_bloc.dart';
import 'package:housizy/features/payment/domain/datasource/razorpay_remote_datasource.dart';
import 'package:housizy/features/payment/domain/datasource/razorpay_remote_datasource_impl.dart';
import 'package:housizy/features/payment/domain/repository/razorpay_repository.dart';
import 'package:housizy/features/payment/domain/repository/razorpay_repository_impl.dart';
import 'package:housizy/features/payment/presentation/bloc/razorpay_bloc.dart';
import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/address_pincodes/address_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/claim_voucher/claim_voucher_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/gst/gst_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/gst/gst_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/logout/logout_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/logout/logout_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/policies/legal_and_policies_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/policies/legal_and_policies_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/profile/profile_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/projects_sites/projects_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/projects_sites/projects_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/refer_earn/refer_earn_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/refer_earn/refer_earn_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/return_claim/return_claim_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/rfq/rfq_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/datasource/team_approvals/team_remote_datasource.dart';
import 'package:housizy/features/profile/domain/datasource/team_approvals/team_remote_datasource_impl.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository.dart';
import 'package:housizy/features/profile/domain/repository/claim_voucher/claim_voucher_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository.dart';
import 'package:housizy/features/profile/domain/repository/gst/gst_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/logout/logout_repository.dart';
import 'package:housizy/features/profile/domain/repository/logout/logout_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/policies/legal_and_policies_repository.dart';
import 'package:housizy/features/profile/domain/repository/policies/legal_and_policies_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository.dart';
import 'package:housizy/features/profile/domain/repository/profile/profile_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository.dart';
import 'package:housizy/features/profile/domain/repository/projects_sites/projects_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository.dart';
import 'package:housizy/features/profile/domain/repository/refer_earn/refer_earn_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository.dart';
import 'package:housizy/features/profile/domain/repository/return_claim/return_claim_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository.dart';
import 'package:housizy/features/profile/domain/repository/rfq/rfq_repository_impl.dart';
import 'package:housizy/features/profile/domain/repository/team_approvals/team_repository.dart';
import 'package:housizy/features/profile/domain/repository/team_approvals/team_repository_impl.dart';
import 'package:housizy/features/profile/presentation/bloc/addresses_pincodes/address_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/claim_voucher/claim_voucher_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/gst/gst_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/logout/logout_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/policies/legal_and_policies_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/project_sites/projects_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/refer_earn/refer_earn_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/team_approvals/team_bloc.dart';
import 'package:housizy/features/quantity_selector/domain/datasource/quantity_selector_datasource.dart';
import 'package:housizy/features/quantity_selector/domain/datasource/quantity_selector_datasource_impl.dart';
import 'package:housizy/features/quantity_selector/domain/repository/quantity_selector_repository.dart';
import 'package:housizy/features/quantity_selector/domain/repository/quantity_selector_repository_impl.dart';
import 'package:housizy/features/quantity_selector/presentation/bloc/quantity_selector_bloc.dart';
import 'package:housizy/features/rmc/domain/datasource/rmc_remote_datasource.dart';
import 'package:housizy/features/rmc/domain/datasource/rmc_remote_datasource_impl.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository_impl.dart';
import 'package:housizy/features/rmc/presentation/bloc/leads/rmc_leads_bloc.dart';
import 'package:housizy/features/rmc/presentation/bloc/listings/rmc_listings_bloc.dart';
import 'package:housizy/features/rmc/presentation/bloc/quote/rmc_quote_bloc.dart';
import 'package:housizy/features/search/domain/datasource/search_remote_datasource.dart';
import 'package:housizy/features/search/domain/datasource/search_remote_datasource_impl.dart';
import 'package:housizy/features/search/domain/repository/search_repository.dart';
import 'package:housizy/features/search/domain/repository/search_repository_impl.dart';
import 'package:housizy/features/search/presentation/bloc/search_bloc.dart';
import 'package:housizy/features/setup_account/domain/datasource/setup_account_remote_datasource.dart';
import 'package:housizy/features/setup_account/domain/datasource/setup_account_remote_datasource_impl.dart';
import 'package:housizy/features/setup_account/domain/repository/setup_account_repository.dart';
import 'package:housizy/features/setup_account/domain/repository/setup_account_repository_impl.dart';
import 'package:housizy/features/setup_account/presentation/bloc/setup_account_bloc.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  await _registerCore();
  // await _registerSplash();
  await _registerAuth();
  await _registerSetupAccount();
  await _registerHome();
  await _registerSearch();
  await registerQuantitySelector();
  await _registerDiscover();
  await _registerCart();
  await _registerOrders();
  await _registerProfile();

  await registerProjectsAndSites();
  await registerTeamAndApprovals();
  await registerRfq();
  await registerAddressPincode();
  await registerGstBilling();
  await registerReferEarn();
  await registerClaimVoucher();
  await registerReturnClaim();
  await registerLogout();

  await registerTracking();
  await registerDeliveredOrder();

  await registerDiscoverProducts();
  await registerProductDetails();
  await registerReorderHistory();
  await registerNotifications();
  await registerRazorpay();
  await registerLegalAndPolicies();
  await registerRmc();
}

Future<void> _registerCore() async {
  sl.registerLazySingleton<SessionManager>(() => SessionManager());
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<NetworkClient>().dio));
  sl.registerLazySingleton<NetworkClient>(
    () => NetworkClient(sl<SessionManager>()),
  );
  sl.registerLazySingleton<SessionService>(() => SessionService());
}

Future<void> _registerAuth() async {
  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AuthRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(sl<AuthRemoteDatasource>()),
  );

  sl.registerFactory<LoginBloc>(
    () => LoginBloc(authRepository: sl<AuthRepository>()),
  );

  sl.registerFactory<SignupBloc>(() => SignupBloc(sl<AuthRepository>()));

  sl.registerFactory<OtpBloc>(() => OtpBloc(sl<AuthRepository>()));

  sl.registerFactory<ForgotPasswordBloc>(
    () => ForgotPasswordBloc(sl<AuthRepository>()),
  );
}

Future<void> _registerSetupAccount() async {
  sl.registerLazySingleton<SetupAccountRemoteDatasource>(
    () => SetupAccountRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<SetupAccountRepository>(
    () => SetupAccountRepositoryImpl(sl<SetupAccountRemoteDatasource>()),
  );

  sl.registerFactory(() => SetupAccountBloc(sl<SetupAccountRepository>()));
}

// Future<void> _registerSplash() async {
//   sl.registerLazySingleton<SplashVideoDatasource>(
//     () => SplashVideoDatasourceImpl(sl<ApiClient>()),
//   );

//   sl.registerLazySingleton<SplashVideoRepository>(
//     () => SplashVideoRepositoryImpl(sl<SplashVideoDatasource>()),
//   );

//   sl.registerFactory(() => SplashVideoBloc(sl<SplashVideoRepository>()));
// }

Future<void> _registerHome() async {
  sl.registerLazySingleton<HomeRemoteDatasource>(
    () => HomeRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(sl<HomeRemoteDatasource>()),
  );

  sl.registerFactory<HomeBloc>(
    () => HomeBloc(sl<HomeRepository>(), sl<CartRepository>()),
  );
}

Future<void> _registerDiscover() async {
  sl.registerLazySingleton<DiscoverRemoteDatasource>(
    () => DiscoverRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<DiscoverRepository>(
    () => DiscoverRepositoryImpl(sl()),
  );

  sl.registerFactory(
    () => DiscoverBloc(sl<DiscoverRepository>(), sl<CartRepository>()),
  );
}

Future<void> _registerCart() async {
  sl.registerLazySingleton<CartRemoteDatasource>(
    () => CartRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(sl<CartRemoteDatasource>()),
  );

  sl.registerFactory(() => CartBloc(sl<CartRepository>()));

  // Shared across home/discover/search so cart badge count stays in sync.
  sl.registerLazySingleton<CartSummaryCubit>(
    () => CartSummaryCubit(sl<CartRepository>(), sl<CartCubit>()),
  );
}

Future<void> _registerOrders() async {
  sl.registerLazySingleton<OrdersRemoteDatasource>(
    () => OrdersRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(sl<OrdersRemoteDatasource>()),
  );

  sl.registerFactory<OrdersBloc>(() => OrdersBloc(sl<OrdersRepository>()));
}

Future<void> _registerProfile() async {
  sl.registerLazySingleton<ProfileRemoteDatasource>(
    () => ProfileRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl<ProfileRemoteDatasource>()),
  );

  sl.registerFactory<ProfileBloc>(() => ProfileBloc(sl<ProfileRepository>()));
}

Future<void> registerProjectsAndSites() async {
  sl.registerLazySingleton<ProjectsRemoteDatasource>(
    () => ProjectsRemoteDatasourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<ProjectsRepository>(
    () => ProjectsRepositoryImpl(sl<ProjectsRemoteDatasource>()),
  );
  sl.registerFactory(() => ProjectsBloc(sl<ProjectsRepository>()));
}

Future<void> registerTeamAndApprovals() async {
  sl.registerLazySingleton<TeamRemoteDatasource>(
    () => TeamRemoteDatasourceImpl(),
  );

  sl.registerLazySingleton<TeamRepository>(
    () => TeamRepositoryImpl(sl<TeamRemoteDatasource>()),
  );

  sl.registerFactory(() => TeamBloc(sl<TeamRepository>()));
}

Future<void> registerRfq() async {
  sl.registerLazySingleton<RfqRemoteDatasource>(
    () => RfqRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<RfqRepository>(
    () => RfqRepositoryImpl(sl<RfqRemoteDatasource>()),
  );

  sl.registerFactory(() => RfqBloc(sl<RfqRepository>()));
}

Future<void> registerAddressPincode() async {
  sl.registerLazySingleton<AddressRemoteDatasource>(
    () => AddressRemoteDatasourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<AddressRepository>(
    () => AddressRepositoryImpl(sl<AddressRemoteDatasource>()),
  );
  sl.registerFactory(() => AddressBloc(sl<AddressRepository>()));
}

Future<void> registerGstBilling() async {
  sl.registerLazySingleton<GstRemoteDatasource>(
    () => GstRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<GstRepository>(
    () => GstRepositoryImpl(sl<GstRemoteDatasource>()),
  );

  sl.registerFactory(() => GstBloc(sl<GstRepository>()));
}

Future<void> registerReferEarn() async {
  sl.registerLazySingleton<ReferEarnRemoteDatasource>(
    () => ReferEarnRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<ReferEarnRepository>(
    () => ReferEarnRepositoryImpl(sl<ReferEarnRemoteDatasource>()),
  );

  sl.registerFactory<ReferEarnBloc>(
    () => ReferEarnBloc(sl<ReferEarnRepository>()),
  );
}

Future<void> registerClaimVoucher() async {
  sl.registerLazySingleton<ClaimVoucherDatasource>(
    () => ClaimVoucherDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<ClaimVoucherRepository>(
    () => ClaimVoucherRepositoryImpl(sl<ClaimVoucherDatasource>()),
  );

  sl.registerFactory<ClaimVoucherBloc>(
    () => ClaimVoucherBloc(sl<ClaimVoucherRepository>()),
  );
}

Future<void> registerReturnClaim() async {
  sl.registerLazySingleton<ReturnClaimRemoteDatasource>(
    () => ReturnClaimRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<ReturnClaimRepository>(
    () => ReturnClaimRepositoryImpl(sl<ReturnClaimRemoteDatasource>()),
  );
}

Future<void> registerLogout() async {
  sl.registerLazySingleton<LogoutDatasource>(
    () => LogoutDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<LogoutRepository>(
    () => LogoutRepositoryImpl(sl<LogoutDatasource>()),
  );

  sl.registerFactory(() => LogoutBloc(sl<LogoutRepository>()));
}

Future<void> registerTracking() async {
  sl.registerLazySingleton<TrackingRemoteDatasource>(
    () => TrackingRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<TrackingRepository>(
    () => TrackingRepositoryImpl(sl<TrackingRemoteDatasource>()),
  );

  sl.registerFactory(() => TrackingBloc(sl<TrackingRepository>()));
}

Future<void> registerDeliveredOrder() async {
  sl.registerLazySingleton<DeliveredOrderRemoteDatasource>(
    () => DeliveredOrderRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<DeliveredOrderRepository>(
    () => DeliveredOrderRepositoryImpl(sl<DeliveredOrderRemoteDatasource>()),
  );

  sl.registerFactory(() => DeliveredOrderBloc(sl<DeliveredOrderRepository>()));
}

Future<void> registerDiscoverProducts() async {
  sl.registerLazySingleton<DiscoverProductsRemoteDatasource>(
    () => DiscoverProductsRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<DiscoverProductsRepository>(
    () =>
        DiscoverProductsRepositoryImpl(sl<DiscoverProductsRemoteDatasource>()),
  );

  sl.registerFactory(
    () => DiscoverProductsBloc(sl<DiscoverProductsRepository>()),
  );
}

Future<void> registerProductDetails() async {
  sl.registerLazySingleton<ProductDetailsRemoteDatasource>(
    () => ProductDetailsRemoteDatasourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<ProductDetailsRepository>(
    () => ProductDetailsRepositoryImpl(sl<ProductDetailsRemoteDatasource>()),
  );
  sl.registerLazySingleton<CartCubit>(() => CartCubit());
  sl.registerFactory(
    () => ProductDetailsBloc(sl<ProductDetailsRepository>(), sl<CartCubit>()),
  );
}

Future<void> registerReorderHistory() async {
  sl.registerLazySingleton<ReorderHistoryRemoteDatasource>(
    () => ReorderHistoryRemoteDatasourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<ReorderHistoryRepository>(
    () => ReorderHistoryRepositoryImpl(sl<ReorderHistoryRemoteDatasource>()),
  );
  sl.registerFactory(() => ReorderHistoryBloc(sl<ReorderHistoryRepository>()));
}

Future<void> registerNotifications() async {
  sl.registerLazySingleton<NotificationsRemoteDatasource>(
    () => NotificationsRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl<NotificationsRemoteDatasource>()),
  );

  sl.registerFactory(() => NotificationsBloc(sl<NotificationsRepository>()));
}

Future<void> registerRazorpay() async {
  sl.registerLazySingleton<RazorpayRemoteDatasource>(
    () => RazorpayRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<RazorpayRepository>(
    () => RazorpayRepositoryImpl(sl<RazorpayRemoteDatasource>()),
  );

  sl.registerFactory<RazorpayBloc>(
    () => RazorpayBloc(sl<RazorpayRepository>()),
  );
}

Future<void> registerLegalAndPolicies() async {
  sl.registerLazySingleton<LegalAndPoliciesRemoteDatasource>(
    () => LegalAndPoliciesRemoteDatasourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<LegalAndPoliciesRepository>(
    () =>
        LegalAndPoliciesRepositoryImpl(sl<LegalAndPoliciesRemoteDatasource>()),
  );
  sl.registerFactory(
    () => LegalAndPoliciesBloc(sl<LegalAndPoliciesRepository>()),
  );
}

Future<void> registerQuantitySelector() async {
  sl.registerLazySingleton<QuantitySelectorDatasource>(
    () => QuantitySelectorDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<QuantitySelectorRepository>(
    () => QuantitySelectorRepositoryImpl(sl<QuantitySelectorDatasource>()),
  );

  sl.registerFactory(
    () => QuantitySelectorBloc(repository: sl<QuantitySelectorRepository>()),
  );
}

Future<void> registerRmc() async {
  sl.registerLazySingleton<RmcRemoteDatasource>(
    () => RmcRemoteDatasourceImpl(sl<ApiClient>()),
  );
  sl.registerLazySingleton<RmcRepository>(
    () => RmcRepositoryImpl(sl<RmcRemoteDatasource>()),
  );
  sl.registerFactory(() => RmcListingsBloc(sl<RmcRepository>()));
  sl.registerFactory(() => RmcLeadsBloc(sl<RmcRepository>()));
  sl.registerFactory(
    () => RmcQuoteBloc(sl<RmcRepository>(), sl<ProfileRepository>()),
  );
}

Future<void> _registerSearch() async {
  sl.registerLazySingleton<SearchRemoteDatasource>(
    () => SearchRemoteDatasourceImpl(sl<ApiClient>()),
  );

  sl.registerLazySingleton<SearchRepository>(
    () => SearchRepositoryImpl(sl<SearchRemoteDatasource>()),
  );

  sl.registerFactory<SearchBloc>(() => SearchBloc(sl<SearchRepository>()));
}
