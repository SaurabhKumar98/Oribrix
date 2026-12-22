import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/storage/app_preferences.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/cart_refresh_signal.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
import 'package:housizy/features/cart/presentation/widgets/address_bottomsheet.dart';
import 'package:housizy/features/cart/presentation/widgets/cartSuggestedProducts.dart';
import 'package:housizy/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:housizy/features/cart/presentation/widgets/checkout_button.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_preferences.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_tile.dart';
import 'package:housizy/features/cart/presentation/widgets/gstSelectioncard.dart';
import 'package:housizy/features/cart/presentation/widgets/showSiteOfferDialog.dart';
import 'package:housizy/features/cart/presentation/widgets/summary_card.dart';
import 'package:housizy/features/profile/domain/repository/addresses_pincodes/address_repository.dart';

class CartScreen extends StatelessWidget {
  final bool isBackButton;
  final String? rfqId;

  const CartScreen({super.key, this.isBackButton = false, this.rfqId});

  @override
  Widget build(BuildContext context) {
    final quotationId = rfqId?.trim() ?? '';
    return BlocProvider(
      create: (_) => sl<CartBloc>()
        ..add(
          CartInitialLoaded(rfqId: quotationId.isEmpty ? null : quotationId),
        ),
      child: _CartView(
        isBackButton: isBackButton,
        rfqId: quotationId.isEmpty ? null : quotationId,
      ),
    );
  }
}

class _CartView extends StatefulWidget {
  final bool isBackButton;
  final String? rfqId;

  const _CartView({required this.isBackButton, this.rfqId});

  @override
  State<_CartView> createState() => _CartViewState();
}

class _CartViewState extends State<_CartView> {
  /// Every productId seen while this cart screen was open.
  final Set<String> _seenProductIds = {};
  final Set<String> _removedProductIds = {};
  CartSummaryCubit? _summaryCubit;

  @override
  void initState() {
    super.initState();
    _summaryCubit = context.read<CartSummaryCubit>();
    CartRefreshSignal.instance.addListener(_onExternalCartRefresh);
  }

  void _onExternalCartRefresh() {
    if (!mounted) return;
    context.read<CartBloc>().add(const CartInitialLoaded());
  }

  @override
  void dispose() {
    CartRefreshSignal.instance.removeListener(_onExternalCartRefresh);
    if ((widget.rfqId ?? '').isNotEmpty) {
      _summaryCubit?.getCartSummary();
    }
    super.dispose();
  }

  Future<List<CartAddressModel>> _loadDeliveryAddresses(
    List<CartAddressModel> fallback,
  ) async {
    try {
      final repo = sl<AddressRepository>();
      final first = await repo.getAddresses(page: 1);
      final saved = [...first.data.addresses];
      final pages = first.data.pagination.totalPages;
      for (var page = 2; page <= pages && page <= 5; page++) {
        final next = await repo.getAddresses(page: page);
        saved.addAll(next.data.addresses);
      }
      if (saved.isEmpty) return fallback;

      final selectedId = fallback
          .where((address) => address.isSelect)
          .map((address) => address.addressId)
          .firstOrNull;

      final mapped = saved.map((address) {
        final site = address.siteId.trim();
        return CartAddressModel(
          addressId: address.addressId,
          siteId: site.isEmpty ? null : site,
          siteName: address.siteName.trim().isEmpty ? null : address.siteName,
          fullName: address.fullName,
          mobileNo: address.mobileNo,
          alternateMobileNo: address.alternateMobileNo,
          recipientDetailsComplete: address.recipientDetailsComplete,
          address: address.address,
          landmark: address.landmark,
          city: address.city,
          state: address.state,
          pinCode: address.pinCode,
          addressType: address.addressType,
          isSelect: selectedId != null
              ? address.addressId == selectedId
              : address.isSelect,
        );
      }).toList();

      final known = mapped.map((address) => address.addressId).toSet();
      for (final extra in fallback) {
        if (!known.contains(extra.addressId)) mapped.add(extra);
      }
      return mapped;
    } catch (_) {
      return fallback;
    }
  }

  void _handleItemRemoved(String productId) {
    _seenProductIds.add(productId);
    _removedProductIds.add(productId);
  }

  void _syncSeenProducts(CartState state) {
    final currentIds =
        state.cart?.items.map((e) => e.productId).toSet() ?? <String>{};

    // Anything that disappeared from cart (swipe delete OR qty -> 0) must
    // go back to previous screens as itemCount: 0.
    for (final id in _seenProductIds) {
      if (!currentIds.contains(id)) {
        _removedProductIds.add(id);
      }
    }

    _seenProductIds.addAll(currentIds);
  }

  void _popWithCartResult([CartState? maybeState]) {
    final state = maybeState ?? context.read<CartBloc>().state;
    _syncSeenProducts(state);

    final currentCounts = <String, int>{
      for (final item in state.cart?.items ?? const [])
        item.productId: item.quantity,
    };

    final allIds = <String>{..._seenProductIds, ..._removedProductIds};

    final products = <Map<String, dynamic>>[
      for (final productId in allIds)
        {
          'productId': productId,
          // Missing from cart = removed → force previous screen qty to 0.
          'itemCount': currentCounts[productId] ?? 0,
        },
    ];

    debugPrint('CART POP RESULT => $products');
    context.pop({'products': products});
  }

  Widget _offersTile(BuildContext context, CartState state) {
    final theme = context.appTheme;
    final cart = state.cart;
    final hasVoucher = cart?.appliedCouponId != null;
    final siteDiscount = cart?.activeSiteOffer;
    final hasSiteOffer = siteDiscount != null;
    final isApplied = hasVoucher || hasSiteOffer;
    final saved = cart?.cartDiscount ?? 0;

    final title = hasVoucher
        ? 'Voucher applied'
        : hasSiteOffer
        ? 'Site offer applied'
        : 'Apply code';

    final subtitle = hasVoucher
        ? 'You save ₹${saved.toStringAsFixed(2)} on this order'
        : hasSiteOffer
        ? '${siteDiscount.label} for ${siteDiscount.siteName} • You save ₹${siteDiscount.discountAmount.toStringAsFixed(2)}'
        : 'Apply a coupon to save more';

    return Material(
      color: theme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radius(16)),
        side: BorderSide(
          color: isApplied ? theme.navy : theme.border.withValues(alpha: 0.6),
          width: isApplied ? 1.2 : 0.8,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          context.push(AppRoutes.cartOffers, extra: context.read<CartBloc>());
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: context.wp(3.5),
            vertical: context.hp(1),
          ),
          child: Row(
            children: [
              Container(
                width: context.wp(9.5),
                height: context.wp(9.5),
                decoration: BoxDecoration(
                  color: theme.navy.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.radius(10)),
                ),
                child: Icon(
                  Icons.local_offer_rounded,
                  color: theme.navy,
                  size: context.sp(18),
                ),
              ),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: context.sp(14),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    SizedBox(height: context.hp(0.2)),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w600,
                        color: theme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: context.wp(2)),
              if (state.applyingCoupon)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (isApplied)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(0.5),
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(context.radius(20)),
                  ),
                  child: Text(
                    'Applied',
                    style: TextStyle(
                      fontSize: context.sp(11.5),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View',
                      style: TextStyle(
                        fontSize: context.sp(12),
                        fontWeight: FontWeight.w700,
                        color: theme.navy,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: context.sp(19),
                      color: theme.navy,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext context, String title, {String? badge}) {
    final theme = context.appTheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(1)),
      child: Row(
        children: [
          Container(
            width: 4,
            height: context.sp(15),
            decoration: BoxDecoration(
              color: theme.navy,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(width: context.wp(2)),
          Text(
            title,
            style: TextStyle(
              fontSize: context.sp(15),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          if (badge != null) ...[
            SizedBox(width: context.wp(2)),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(2.2),
                vertical: context.hp(0.2),
              ),
              decoration: BoxDecoration(
                color: theme.navy.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.radius(20)),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w800,
                  color: theme.navy,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _emptyView(BuildContext context, CartState state) {
    final theme = context.appTheme;

    return Column(
      children: [
        SizedBox(height: context.hp(4)),
        Center(child: AppLottie(asset: AppLottieAssets.cartEmpty, height: 260)),
        SizedBox(height: context.hp(1)),
        Text(
          'Your cart is empty',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(20),
            fontWeight: FontWeight.w800,
            color: theme.textPrimary,
          ),
        ),
        SizedBox(height: context.hp(0.8)),
        Text(
          'Looks like you haven\'t added anything yet.\nAdd some products to get started.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: context.sp(13),
            height: 1.4,
            color: theme.textSecondary,
          ),
        ),
        SizedBox(height: context.hp(3)),
        SizedBox(
          width: context.wp(60),
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: theme.navy,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radius(14)),
              ),
            ),
            onPressed: () => _popWithCartResult(),
            child: Text(
              'Continue shopping',
              style: TextStyle(
                fontSize: context.sp(14),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _bottomBar(
    BuildContext context,
    CartState state,
    List<CartAddressModel> addresses,
    CartAddressModel? selectedAddress,
  ) {
    final theme = context.appTheme;

    return Container(
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radius(22)),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(4),
            context.hp(1),
            context.wp(4),
            context.hp(0.8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              deliveryCheckoutAddress(
                context,
                selectedAddress: selectedAddress,
                onChange: () {
                  showAddressBottomSheet(
                    context,
                    addresses: addresses,
                    loadAddresses: () => _loadDeliveryAddresses(addresses),
                    onSelect: (address) async {
                      await AppPreferences.saveLocation(
                        addressId: address.addressId,
                        fullAddress: address.address,
                        stage: address.siteName ?? address.addressType,
                        area: address.city,
                        latitude: address.latitude ?? 0,
                        longitude: address.longitude ?? 0,
                      );

                      if (!context.mounted) return;

                      context.read<CartBloc>().add(
                        UpdateCartInstructions(
                          addressId: address.addressId,
                          siteId: address.siteId,
                        ),
                      );
                    },
                    onAddAddress: () async {
                      final result = await context.push(AppRoutes.addAddress);

                      if (!context.mounted) {
                        return;
                      }

                      if (result == true) {
                        context.read<CartBloc>().add(const CartInitialLoaded());
                      }
                    },
                    onUseLiveLocation: (prefill) async {
                      // GPS fetched → open Add Address with fields autofilled
                      // (house / building number left blank for the user).
                      final result = await context.push(
                        AppRoutes.addAddress,
                        extra: prefill,
                      );

                      if (!context.mounted) return;

                      if (result == true) {
                        context.read<CartBloc>().add(const CartInitialLoaded());
                      }
                    },
                  );
                },
              ),
              if (selectedAddress != null) ...[
                SizedBox(height: context.hp(0.9)),
                checkoutButton(context, state),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Prefer cart `isSelect`. If none, use AppPreferences — never silently
  /// fall back to `addresses.first` (that was showing the previous address).
  CartAddressModel? _resolveSelectedAddress(List<CartAddressModel> addresses) {
    final selected = addresses.where((a) => a.isSelect).toList();
    if (selected.isNotEmpty) return selected.first;

    final prefsId = AppPreferences.getSelectedAddressId();
    final prefsLat = AppPreferences.getSelectedLatitude();
    final prefsLng = AppPreferences.getSelectedLongitude();
    final prefsAddress = AppPreferences.getSelectedFullAddress();

    if (prefsId != null && prefsId.isNotEmpty) {
      final match = addresses.where((a) => a.addressId == prefsId).toList();
      if (match.isNotEmpty) return match.first;
    }

    // Live address id is not in cart.addresses after PATCH — show from prefs.
    final isLive =
        prefsId == 'current_location' ||
        (prefsId != null &&
            prefsId.isNotEmpty &&
            prefsLat != null &&
            prefsLng != null &&
            !addresses.any((a) => a.addressId == prefsId));

    if (isLive && prefsLat != null && prefsLng != null) {
      return CartAddressModel(
        addressId: prefsId ?? 'current_location',
        siteName: 'Live location',
        mobileNo: '',
        address: prefsAddress ?? 'Current location',
        landmark: '',
        city: '',
        state: '',
        pinCode: 0,
        addressType: 'Live',
        isSelect: true,
        latitude: prefsLat,
        longitude: prefsLng,
      );
    }

    return null;
  }

  String _cartTitle(CartState state) {
    if ((widget.rfqId ?? '').isEmpty) return 'My Cart';
    final number = state.cart?.rfqExpiry?.rfqNumber.trim() ?? '';
    return number.isNotEmpty ? number : 'Quotation';
  }

  Widget _expiryBanner(BuildContext context, RfqExpiry expiry) {
    final expired = expiry.isExpired;
    final color = expired ? context.appTheme.error : Colors.orange.shade800;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3.5),
        vertical: context.hp(1.1),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.radius(14)),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        expiry.expiryText ?? (expired ? 'Expired' : ''),
        style: TextStyle(
          fontSize: context.sp(13),
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CartBloc, CartState>(
          listenWhen: (prev, curr) =>
              prev.cart?.items.length != curr.cart?.items.length ||
              prev.cart?.cartSubTotal != curr.cart?.cartSubTotal,
          listener: (context, state) {
            final quotationId = state.quotationRfqId.trim();
            context.read<CartSummaryCubit>().getCartSummary(
              rfqId: quotationId.isEmpty ? null : quotationId,
            );
          },
        ),
        BlocListener<CartBloc, CartState>(
          listenWhen: (prev, curr) =>
              prev.siteOfferPopup != curr.siteOfferPopup &&
              curr.siteOfferPopup != null,
          listener: (context, state) {
            final offer = state.siteOfferPopup!;
            context.read<CartBloc>().add(const ClearSiteOfferPopup());
            showSiteOfferDialog(context, offer);
          },
        ),
        BlocListener<CartBloc, CartState>(
          listenWhen: (prev, curr) =>
              prev.expressCheckoutConfirmation !=
                  curr.expressCheckoutConfirmation ||
              prev.expressOnlineReady != curr.expressOnlineReady,
          listener: (context, state) {
            final confirmation = state.expressCheckoutConfirmation;
            final onlineReady = state.expressOnlineReady;
            if (confirmation == null && !onlineReady) return;
            context.read<CartBloc>().add(const ClearExpressCheckoutPrompt());
            if (confirmation != null) {
              showUpdatedExpressTotalDialog(context, confirmation);
            } else if (onlineReady) {
              startExpressOnlinePayment(context);
            }
          },
        ),
      ],
      child: BlocConsumer<CartBloc, CartState>(
        listener: (context, state) {
          if (state.placeOrderSuccess) {
            context.go(AppRoutes.orderPlaced);
          }

          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            AppToast.error(context, state.errorMessage!);
            context.read<CartBloc>().add(const ClearErrorMessage());
          }
        },
        builder: (context, state) {
          if (state.loading && state.cart == null) {
            return Scaffold(
              backgroundColor: context.appTheme.background,
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          final items = state.cart?.items ?? [];
          final isCartEmpty = items.isEmpty;

          final cartProductIds = items.map((e) => e.productId).toSet();
          final suggestedProducts = (state.cart?.suggestedProducts ?? [])
              .where((p) => !cartProductIds.contains(p.productId))
              .toList();

          final addresses = state.cart?.addresses ?? [];
          final selectedAddress = _resolveSelectedAddress(addresses);

          _syncSeenProducts(state);

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                return;
              }

              _popWithCartResult();
            },
            child: Scaffold(
              appBar: AppAppBar(
                title: _cartTitle(state),
                onBackTap: () {
                  _popWithCartResult();
                },
              ),
              backgroundColor: context.appTheme.background,
              bottomNavigationBar: isCartEmpty
                  ? null
                  : _bottomBar(context, state, addresses, selectedAddress),
              body: Stack(
                children: [
                  SafeArea(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: context.hp(0.8)),
                          if (state.cart?.rfqExpiry?.expiryText != null) ...[
                            _expiryBanner(context, state.cart!.rfqExpiry!),
                            SizedBox(height: context.hp(1.2)),
                          ],
                          if (isCartEmpty)
                            _emptyView(context, state)
                          else ...[
                            _sectionHeader(
                              context,
                              'Your items',
                              badge: '${items.length}',
                            ),
                            SizedBox(height: context.hp(0.9)),
                            ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: context.hp(0.9)),
                              itemBuilder: (context, index) {
                                final item = items[index];

                                return cartItemCard(
                                  context,
                                  isExpressDelivery:
                                      state.cart?.isExpressOpted ?? false,
                                  item: item,
                                  bloc: context.read<CartBloc>(),
                                  onItemRemoved: () {
                                    _handleItemRemoved(item.productId);
                                  },
                                );
                              },
                            ),
                            if (suggestedProducts.isNotEmpty) ...[
                              SizedBox(height: context.hp(1.8)),
                              CartSuggestedProducts(
                                products: suggestedProducts,
                                addingProductId: state.addingSuggestedProductId,
                                onAdd: (p) {
                                  context.read<CartBloc>().add(
                                    CartSuggestedProductAdded(
                                      productId: p.productId,
                                      quantity: p.minOrderQuantity,
                                    ),
                                  );
                                },
                                onTap: (p) async {
                                  await context.push(
                                    AppRoutes.productDetails,
                                    extra: {'productId': p.productId},
                                  );

                                  if (!context.mounted) {
                                    return;
                                  }

                                  context.read<CartBloc>().add(
                                    const CartInitialLoaded(),
                                  );
                                },
                              ),
                            ],
                            SizedBox(height: context.hp(1.8)),
                            _sectionHeader(context, 'Delivery'),
                            SizedBox(height: context.hp(0.9)),
                            deliveryPreference(context),
                            SizedBox(height: context.hp(1.8)),
                            summaryCard(context, state),
                            SizedBox(height: context.hp(1.8)),
                            _offersTile(context, state),
                            SizedBox(height: context.hp(1.4)),
                            gstSelectionCard(context),
                          ],
                          SizedBox(height: context.hp(2)),
                        ],
                      ),
                    ),
                  ),
                  if (state.loading && state.cart != null)
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
