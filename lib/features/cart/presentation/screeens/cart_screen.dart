import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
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

class CartScreen extends StatelessWidget {
  final bool isBackButton;

  const CartScreen({super.key, this.isBackButton = false});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CartBloc>()..add(const CartInitialLoaded()),
      child: _CartView(isBackButton: isBackButton),
    );
  }
}

class _CartView extends StatefulWidget {
  final bool isBackButton;

  const _CartView({required this.isBackButton});

  @override
  State<_CartView> createState() => _CartViewState();
}

class _CartViewState extends State<_CartView> {
  final Map<String, int> _initialProductCounts = {};
  final Set<String> _removedProductIds = {};

  bool _initialCountsCaptured = false;

  void _captureInitialCounts(CartState state) {
    if (_initialCountsCaptured || state.loading || state.cart == null) {
      return;
    }

    for (final item in state.cart!.items) {
      _initialProductCounts[item.productId] = item.quantity;
    }

    _initialCountsCaptured = true;
  }

  void _handleItemRemoved(String productId) {
    _removedProductIds.add(productId);
  }

  void _popWithCartResult(CartState state) {
    final currentItems = state.cart?.items ?? [];

    final currentProductCounts = <String, int>{
      for (final item in currentItems) item.productId: item.quantity,
    };

    final products = <Map<String, dynamic>>[];

    for (final productId in _removedProductIds) {
      products.add({'productId': productId, 'itemCount': 0});
    }

    final allProductIds = <String>{
      ..._initialProductCounts.keys,
      ...currentProductCounts.keys,
    };

    for (final productId in allProductIds) {
      if (_removedProductIds.contains(productId)) {
        continue;
      }

      final initialCount = _initialProductCounts[productId] ?? 0;
      final currentCount = currentProductCounts[productId] ?? 0;

      if (initialCount != currentCount) {
        products.add({'productId': productId, 'itemCount': currentCount});
      }
    }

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
        ? 'You save ₹${saved.toStringAsFixed(0)} on this order'
        : hasSiteOffer
        ? '${siteDiscount.label} for ${siteDiscount.siteName} • You save ₹${siteDiscount.discountAmount.toStringAsFixed(0)}'
        : 'Apply a coupon to save more';

    return Material(
      color: theme.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radius(16)),
        side: BorderSide(
          color: isApplied
              ? theme.primary
              : theme.border.withValues(alpha: 0.6),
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
                  color: theme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.radius(10)),
                ),
                child: Icon(
                  Icons.local_offer_rounded,
                  color: theme.primary,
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
                        color: theme.primary,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: context.sp(19),
                      color: theme.primary,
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
              color: theme.primary,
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
                color: theme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.radius(20)),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w800,
                  color: theme.primary,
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
        Center(
          child: AppLottie(asset: AppLottieAssets.cartEmpty, height: 260),
        ),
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
              backgroundColor: theme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radius(14)),
              ),
            ),
            onPressed: () => _popWithCartResult(state),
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
                    onSelect: (address) {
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
                        context.read<CartBloc>().add(
                          const CartInitialLoaded(),
                        );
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

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CartBloc, CartState>(
          listenWhen: (prev, curr) =>
              prev.cart?.items.length != curr.cart?.items.length ||
              prev.cart?.cartSubTotal != curr.cart?.cartSubTotal,
          listener: (context, state) {
            context.read<CartSummaryCubit>().getCartSummary();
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
          _captureInitialCounts(state);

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

          final selectedAddress = addresses.isEmpty
              ? null
              : addresses.firstWhere(
                  (e) => e.isSelect,
                  orElse: () => addresses.first,
                );

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                return;
              }

              _popWithCartResult(state);
            },
            child: Scaffold(
              appBar: AppAppBar(
                title: 'My Cart',
                onBackTap: () {
                  _popWithCartResult(state);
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
                                    extra: p.productId,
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