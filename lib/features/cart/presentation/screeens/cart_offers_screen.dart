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
          body: SingleChildScrollView(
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
                      fontWeight: FontWeight.w600,
                      fontSize: context.sp(16),
                    ),
                  ),

                  SizedBox(height: context.hp(1)),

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
                            fontSize: context.sp(13),
                            fontWeight: FontWeight.w500,
                            color: context.appTheme.textSecondary,
                          ),
                        ),

                        SizedBox(height: context.hp(.5)),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "₹${referralOffer.walletBalance?.toStringAsFixed(0) ?? "0"}",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: context.sp(20),
                                color: context.appTheme.success,
                              ),
                            ),

                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: cart.isReferralApplied
                                      ? context.appTheme.textSecondary
                                            .withValues(alpha: 0.5)
                                      : context.appTheme.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      context.radius(15),
                                    ),
                                  ),
                                ),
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
                                  cart.isReferralApplied ? "Applied" : "Apply",
                                  style: TextStyle(
                                    fontSize: context.sp(13),
                                    fontWeight: FontWeight.w600,
                                    color: context.appTheme.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (referralOffer.minCartValue != null)
                          Padding(
                            padding: EdgeInsets.only(top: context.hp(.4)),
                            child: Text(
                              "Minimum Cart : ₹${referralOffer.minCartValue}",
                              style: TextStyle(
                                fontSize: context.sp(12),
                                fontWeight: FontWeight.w500,
                                color: context.appTheme.textSecondary,
                              ),
                            ),
                          ),

                        SizedBox(height: context.hp(1)),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: context.hp(2)),

                Text(
                  "Available Vouchers",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: context.sp(16),
                  ),
                ),

                SizedBox(height: context.hp(1)),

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
              ],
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
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: context.hp(.4)),
                    Text(
                      offer.uniqueId ?? "",
                      style: TextStyle(
                        color: context.appTheme.textSecondary,
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: context.wp(3)),

              SizedBox(
                width: context.wp(25),
                height: context.hp(5),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isApplied
                        ? context.appTheme.textSecondary.withValues(alpha: 0.5)
                        : context.appTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(context.radius(15)),
                    ),
                  ),
                  onPressed: isApplied
                      ? null
                      : () {
                          context.read<CartBloc>().add(
                            ApplyCoupon(appliedCouponId: offer.couponId ?? ""),
                          );
                          context.pop();
                        },
                  child: Text(
                    isApplied ? "Applied" : "Apply",
                    style: TextStyle(
                      fontSize: context.sp(12),
                      fontWeight: FontWeight.w600,
                      color: context.appTheme.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
