import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/address_bottomsheet.dart';
import 'package:housizy/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:housizy/features/cart/presentation/widgets/checkout_button.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_preferences.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_tile.dart';
import 'package:housizy/features/cart/presentation/widgets/header.dart';
import 'package:housizy/features/cart/presentation/widgets/summary_card.dart';

class CartScreen extends StatelessWidget {
  final bool isBackButton;
  const CartScreen({super.key, required this.isBackButton});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CartBloc>()..add(const CartInitialLoaded()),
      child: _CartView(isBackButton: isBackButton),
    );
  }
}

class _CartView extends StatelessWidget {
  final bool isBackButton;

  const _CartView({required this.isBackButton});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartBloc, CartState>(
      listener: (context, state) {
        if (state.placeOrderSuccess) {
          AppToast.success(
            context,
            state.placeOrderMessage ?? "Order placed successfully",
          );

          context.push(AppRoutes.dashboard, extra: 3);
        }
        if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
          AppToast.error(context, state.errorMessage!);
        }
      },
      builder: (context, state) {
        if (state.loading) {
          return Center(child: CircularProgressIndicator());
        }

        final items = state.cart?.items ?? [];
        final isCartEmpty = items.isEmpty;

        final selectedAddress = state.cart?.addresses.firstWhere(
          (e) => e.isSelect,
          orElse: () => state.cart!.addresses.first,
        );

        return Scaffold(
          backgroundColor: context.appTheme.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  header(context, isBackButton),

                  SizedBox(height: context.hp(2.2)),

                  if (isCartEmpty) ...[
                    Center(
                      child: AppLottie(
                        asset: AppLottieAssets.emptyCart,
                        height: 300,
                      ),
                    ),
                    Center(
                      child: Text(
                        "Cart is Empty",
                        style: TextStyle(
                          fontSize: context.sp(20),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ] else ...[
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: context.hp(1.5)),
                      itemBuilder: (context, index) {
                        return cartItemCard(
                          context,
                          item: items[index],
                          bloc: context.read<CartBloc>(),
                        );
                      },
                    ),

                    SizedBox(height: context.hp(2.2)),

                    deliveryPreference(context),

                    SizedBox(height: context.hp(2.2)),

                    InkWell(
                      onTap: () {
                        context.push(
                          AppRoutes.cartOffers,
                          extra: context.read<CartBloc>(),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(4),
                          vertical: context.hp(2),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.white,
                          borderRadius: BorderRadius.circular(
                            context.radius(18),
                          ),
                          border: Border.all(color: context.appTheme.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.local_offer_outlined,
                                  color: context.appTheme.success,
                                  size: context.sp(20),
                                ),
                                SizedBox(width: context.wp(2)),
                                Text(
                                  "Apply Offers",
                                  style: TextStyle(
                                    fontSize: context.sp(15),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: context.sp(15),
                                  color: context.appTheme.primary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: context.hp(2.2)),
                    state.updatingAddress
                        ? Center(
                            child: CircularProgressIndicator(
                              color: context.appTheme.primary,
                            ),
                          )
                        : DeliveryTile(
                            address: selectedAddress!,
                            onChange: () {
                              showAddressBottomSheet(
                                context,
                                addresses: state.cart!.addresses,
                                onSelect: (address) {
                                  context.read<CartBloc>().add(
                                    UpdateCartInstructions(
                                      addressId: address.addressId,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                    SizedBox(height: context.hp(2.2)),

                    summaryCard(context, state),

                    SizedBox(height: context.hp(3)),

                    checkoutButton(context, state),
                  ],

                  SizedBox(height: context.hp(12)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
