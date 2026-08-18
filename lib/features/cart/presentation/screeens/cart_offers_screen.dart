import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/widget/app_backbutton.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

class CartOffersScreen extends StatefulWidget {
  const CartOffersScreen({super.key});

  @override
  State<CartOffersScreen> createState() => _CartOffersScreenState();
}

class _CartOffersScreenState extends State<CartOffersScreen> {
  final TextEditingController couponController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final cart = state.cart;

        if (cart == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final referralOffer = cart.applicableOffers
            .where((e) => e.offerType.toUpperCase() == "REFERRAL")
            .cast<ApplicableOfferModel?>()
            .firstOrNull;

        final vouchers = cart.applicableOffers
            .where((e) => e.offerType.toUpperCase() == "COUPON")
            .toList();

        return Scaffold(
          backgroundColor: context.appTheme.background,
          appBar: AppBar(
            leading: Padding(
              padding: EdgeInsets.all(context.radius(10)),
              child: AppBackButton(),
            ),
            title: Text(
              "Offers & Discounts",
              style: TextStyle(
                fontSize: context.sp(20),
                fontWeight: FontWeight.w600,
                color: context.appTheme.black,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(context.wp(4)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(context.wp(3)),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.orange),
                        SizedBox(width: context.wp(2)),
                        Expanded(
                          child: Text(
                            "Only one offer can be applied at a time.",
                            style: TextStyle(fontSize: context.sp(12)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: context.hp(3)),

                  if (referralOffer != null) ...[
                    Text(
                      "Referral Balance",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: context.sp(18),
                      ),
                    ),

                    SizedBox(height: context.hp(1.3)),

                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(context.wp(4)),
                      decoration: BoxDecoration(
                        color: context.appTheme.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: context.appTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Available Wallet Balance",
                            style: TextStyle(
                              color: context.appTheme.textSecondary,
                            ),
                          ),

                          SizedBox(height: context.hp(.5)),

                          Text(
                            "₹${referralOffer.walletBalance?.toStringAsFixed(0) ?? "0"}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: context.sp(26),
                              color: context.appTheme.success,
                            ),
                          ),

                          SizedBox(height: context.hp(.8)),

                          // if (referralOffer.discountAmount != null)
                          //   Text(
                          //     "Discount : ₹${referralOffer.discountAmount}",
                          //     style: TextStyle(
                          //       color: context.appTheme.textSecondary,
                          //     ),
                          //   ),
                          if (referralOffer.minCartValue != null)
                            Padding(
                              padding: EdgeInsets.only(top: context.hp(.4)),
                              child: Text(
                                "Minimum Cart : ₹${referralOffer.minCartValue}",
                                style: TextStyle(
                                  color: context.appTheme.textSecondary,
                                ),
                              ),
                            ),

                          SizedBox(height: context.hp(1)),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: referralOffer.isUsable == true
                                  ? () {
                                      context.read<CartBloc>().add(
                                        const UpdateCartInstructions(
                                          isReferralApplied: true,
                                        ),
                                      );
                                      context.pop();
                                    }
                                  : null,
                              child: Text(
                                cart.isReferralApplied
                                    ? "Applied"
                                    : "Apply Referral",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: context.hp(3)),

                  Text(
                    "Available Vouchers",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: context.sp(18),
                    ),
                  ),

                  SizedBox(height: context.hp(1.2)),

                  if (vouchers.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(context.wp(5)),
                      decoration: BoxDecoration(
                        color: context.appTheme.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Center(child: Text("No vouchers available")),
                    )
                  else
                    ...vouchers.map(
                      (offer) => Padding(
                        padding: EdgeInsets.only(bottom: context.hp(1.5)),
                        child: _voucherCard(context, offer, cart),
                      ),
                    ),

                  SizedBox(height: context.hp(3)),

                  // Text(
                  //   "Redeem Coupon",
                  //   style: TextStyle(
                  //     fontWeight: FontWeight.bold,
                  //     fontSize: context.sp(18),
                  //   ),
                  // ),

                  // SizedBox(height: context.hp(1.2)),

                  // TextField(
                  //   controller: couponController,
                  //   decoration: InputDecoration(
                  //     hintText: "Enter Coupon Code",
                  //     prefixIcon: const Icon(Icons.local_offer_outlined),
                  //     border: OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(14),
                  //     ),
                  //   ),
                  // ),

                  // SizedBox(height: context.hp(1.5)),

                  // SizedBox(
                  //   width: double.infinity,
                  //   child: ElevatedButton(
                  //     onPressed: () {
                  //       if (couponController.text.trim().isEmpty) return;

                  //       context.read<CartBloc>().add(
                  //         ApplyCoupon(
                  //           appliedCouponId: couponController.text.trim(),
                  //         ),
                  //       );

                  //       context.pop();
                  //     },
                  //     child: const Text("Apply Coupon"),
                  //   ),
                  // ),

                  // SizedBox(height: context.hp(4)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _voucherCard(
    BuildContext context,
    ApplicableOfferModel offer,
    CartDataModel cart,
  ) {
    final bool isApplied =
        cart.appliedCouponId != null && cart.appliedCouponId == offer.couponId;

    String discount = "";

    if (offer.percentage != null) {
      discount = "${offer.percentage}% OFF";
    } else if (offer.amount != null) {
      discount = "₹${offer.amount} OFF";
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isApplied ? context.appTheme.primary : context.appTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.local_offer, color: context.appTheme.primary),
              ),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      discount,
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: context.hp(.4)),

                    Text(
                      offer.uniqueId ?? "",
                      style: TextStyle(
                        color: context.appTheme.textSecondary,
                        fontSize: context.sp(12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // if (offer.minCartValue != null) ...[
          //   SizedBox(height: context.hp(1)),

          //   Text(
          //     "Minimum Cart : ₹${offer.minCartValue}",
          //     style: TextStyle(color: context.appTheme.textSecondary),
          //   ),
          // ],

          // if (offer.maxDiscount != null) ...[
          //   SizedBox(height: context.hp(.4)),

          //   Text(
          //     "Maximum Discount : ₹${offer.maxDiscount}",
          //     style: TextStyle(color: context.appTheme.textSecondary),
          //   ),
          // ],
          SizedBox(height: context.hp(1.5)),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isApplied
                  ? null
                  : () {
                      context.read<CartBloc>().add(
                        ApplyCoupon(appliedCouponId: offer.couponId ?? ""),
                      );

                      Navigator.pop(context);
                    },
              child: Text(isApplied ? "Applied" : "Apply"),
            ),
          ),
        ],
      ),
    );
  }
}
