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
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/address_bottomsheet.dart';
import 'package:housizy/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:housizy/features/cart/presentation/widgets/checkout_button.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_preferences.dart';
import 'package:housizy/features/cart/presentation/widgets/delivery_tile.dart';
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

class _CartView extends StatelessWidget {
  final bool isBackButton;

  const _CartView({required this.isBackButton});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartBloc, CartState>(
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

            body: Center(child: CircularProgressIndicator()),
          );
        }

        final items = state.cart?.items ?? [];
        final isCartEmpty = items.isEmpty;

        final addresses = state.cart?.addresses ?? [];

        final selectedAddress = addresses.isEmpty
            ? null
            : addresses.firstWhere(
                (e) => e.isSelect,
                orElse: () => addresses.first,
              );
        return Scaffold(
          appBar: AppAppBar(title: "My Cart"),
          backgroundColor: context.appTheme.background,
          bottomNavigationBar: isCartEmpty
              ? null
              : Container(
                  padding: EdgeInsets.fromLTRB(
                    context.wp(3),
                    context.hp(1),
                    context.wp(3),
                    context.hp(1.2),
                  ),
                  decoration: BoxDecoration(color: context.appTheme.white),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      deliveryCheckoutAddress(
                        context,
                        selectedAddress: selectedAddress,
                        // currentLocation: currentLocation,
                        onChange: () {
                          showAddressBottomSheet(
                            context,
                            addresses: addresses,
                            onSelect: (address) {
                              context.read<CartBloc>().add(
                                UpdateCartInstructions(
                                  addressId: address.addressId,
                                ),
                              );
                            },
                            onAddAddress: () async {
                              final result = await context.push(
                                AppRoutes.addAddress,
                              );

                              if (!context.mounted) return;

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
                        SizedBox(height: context.hp(0.8)),

                        Divider(height: 0.5, color: context.appTheme.border),

                        SizedBox(height: context.hp(0.8)),
                      ],

                      if (selectedAddress != null)
                        checkoutButton(context, state),
                    ],
                  ),
                ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                // vertical: context.hp(1),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: context.hp(2.2)),

                          if (isCartEmpty) ...[
                            Center(
                              child: AppLottie(
                                asset: AppLottieAssets.cartEmpty,
                                height: 300,
                              ),
                            ),
                            Center(
                              child: Text(
                                "Cart is Empty",
                                style: TextStyle(
                                  fontSize: context.sp(20),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ] else ...[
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
                                  vertical: context.hp(1.5),
                                ),
                                decoration: BoxDecoration(
                                  color: context.appTheme.white,
                                  borderRadius: BorderRadius.circular(
                                    context.radius(18),
                                  ),
                                  border: Border.all(
                                    color: context.appTheme.border,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(
                                            context.wp(2),
                                          ),
                                          decoration: BoxDecoration(
                                            color: context.appTheme.success
                                                .withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              context.radius(10),
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.local_offer_outlined,
                                            color: context.appTheme.success,
                                            size: context.sp(20),
                                          ),
                                        ),
                                        SizedBox(width: context.wp(3)),
                                        Text(
                                          "Coupons & Offers",
                                          style: TextStyle(
                                            fontSize: context.sp(14),
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Spacer(),
                                        Icon(
                                          Icons.arrow_forward_ios,
                                          size: context.sp(15),
                                          color: context.appTheme.textSecondary,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: context.hp(2.2)),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  SizedBox(height: context.hp(1.5)),
                              itemBuilder: (context, index) {
                                return cartItemCard(
                                  context,
                                  isExpressDelivery:
                                      state.cart?.isExpressOpted ?? false,
                                  item: items[index],
                                  bloc: context.read<CartBloc>(),
                                );
                              },
                            ),

                            SizedBox(height: context.hp(2.2)),

                            deliveryPreference(context),

                            SizedBox(height: context.hp(2.2)),

                            summaryCard(context, state),

                            SizedBox(height: context.hp(2.2)),

                            // if (state.updatingAddress)
                            //   Center(
                            //     child: CircularProgressIndicator(
                            //       color: context.appTheme.primary,
                            //     ),
                            //   )
                            // else if (selectedAddress != null)
                            //   DeliveryTile(
                            //     address: selectedAddress,
                            //     onChange: () {
                            //       showAddressBottomSheet(
                            //         context,
                            //         addresses: addresses,
                            //         onSelect: (address) {
                            //           context.read<CartBloc>().add(
                            //             UpdateCartInstructions(
                            //               addressId: address.addressId,
                            //             ),
                            //           );
                            //         },
                            //         onAddAddress: () async {
                            //           final result = await context.push(
                            //             AppRoutes.addAddress,
                            //           );

                            //           if (!context.mounted) return;

                            //           if (result == true) {
                            //             context.read<CartBloc>().add(
                            //               const CartInitialLoaded(),
                            //             );
                            //           }
                            //         },
                            //       );
                            //     },
                            //   )
                            // else
                            //   Container(
                            //     padding: EdgeInsets.all(context.wp(4)),
                            //     decoration: BoxDecoration(
                            //       color: context.appTheme.white,
                            //       borderRadius: BorderRadius.circular(
                            //         context.radius(16),
                            //       ),
                            //       border: Border.all(
                            //         color: context.appTheme.border,
                            //       ),
                            //     ),
                            //     child: Row(
                            //       children: [
                            //         Icon(
                            //           Icons.location_off_outlined,
                            //           color: context.appTheme.error,
                            //         ),
                            //         SizedBox(width: context.wp(3)),
                            //         Expanded(
                            //           child: Text(
                            //             "No addresses or sites available.",
                            //             style: TextStyle(
                            //               fontSize: context.sp(15),
                            //               fontWeight: FontWeight.w500,
                            //             ),
                            //           ),
                            //         ),
                            //         SizedBox(width: context.wp(3)),
                            //         ElevatedButton(
                            //           onPressed: () async {
                            //             final result = await context.push(
                            //               AppRoutes.addAddress,
                            //             );
                            //             if (result == true && context.mounted) {
                            //               context.read<CartBloc>().add(
                            //                 const CartInitialLoaded(),
                            //               );
                            //             }
                            //           },
                            //           style: ElevatedButton.styleFrom(
                            //             backgroundColor:
                            //                 context.appTheme.primary,
                            //             shape: RoundedRectangleBorder(
                            //               borderRadius: BorderRadius.circular(
                            //                 context.radius(8),
                            //               ),
                            //             ),
                            //           ),
                            //           child: Text(
                            //             "Add",
                            //             style: TextStyle(
                            //               color: context.appTheme.white,
                            //               fontSize: context.sp(14),
                            //               fontWeight: FontWeight.w500,
                            //             ),
                            //           ),
                            //         ),
                            //       ],
                            //     ),
                            //   ),

                            // SizedBox(height: context.hp(3)),

                            // checkoutButton(context, state),
                          ],

                          SizedBox(height: context.hp(12)),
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
