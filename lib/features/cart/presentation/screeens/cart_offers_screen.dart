import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/date_formatter.dart';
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
  /// Pop only after a successful *apply*, not after remove.
  bool _popAfterCouponSuccess = false;

  @override
  void initState() {
    super.initState();
    // Fresh cart/offers from backend whenever this screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CartBloc>().add(const CartInitialLoaded());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listenWhen: (p, c) => p.applyingCoupon && !c.applyingCoupon,
      listener: (context, state) {
        if (state.errorMessage != null) {
          _popAfterCouponSuccess = false;
          return;
        }
        if (_popAfterCouponSuccess) {
          _popAfterCouponSuccess = false;
          context.pop();
        }
      },
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          final cart = state.cart;

          if (cart == null) {
            return Scaffold(
              backgroundColor: context.appTheme.background,
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          final referralOffer = cart.applicableOffers
              .where((e) => e.offerType.toUpperCase() == "REFERRAL")
              .cast<ApplicableOfferModel?>()
              .firstOrNull;

          final vouchers =
              cart.applicableOffers
                  .where((e) => e.offerType.toUpperCase() == "COUPON")
                  .toList()
                ..sort((a, b) {
                  final au = cart.cartSubTotal >= a.minOrderValue ? 0 : 1;
                  final bu = cart.cartSubTotal >= b.minOrderValue ? 0 : 1;
                  return au.compareTo(bu);
                });

          final siteDiscount = cart.activeSiteOffer;

          return Scaffold(
            backgroundColor: context.appTheme.background,
            appBar: AppBar(
              backgroundColor: context.appTheme.background,
              elevation: 0,
              scrolledUnderElevation: 0,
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
              top: false,
              child: Stack(
                children: [
                  SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  context.wp(4),
                  context.hp(1),
                  context.wp(4),
                  context.hp(3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoBanner(context),
                    SizedBox(height: context.hp(2.5)),

                    if (referralOffer != null) ...[
                      _sectionTitle(context, "Referral Offer"),
                      SizedBox(height: context.hp(1.2)),
                      _referralCard(context, referralOffer, cart),
                      SizedBox(height: context.hp(2.5)),
                    ],

                    if (siteDiscount != null) ...[
                      _sectionTitle(context, "Site Offer"),
                      SizedBox(height: context.hp(1.2)),
                      _siteOfferCard(context, siteDiscount),
                      SizedBox(height: context.hp(2.5)),
                    ],

                    _sectionTitle(context, "Available Vouchers"),
                    SizedBox(height: context.hp(1.2)),

                    if (vouchers.isEmpty)
                      _emptyState(context)
                    else
                      ...vouchers.map(
                        (offer) => Padding(
                          padding: EdgeInsets.only(bottom: context.hp(1.6)),
                          child: _voucherCard(
                            context,
                            offer,
                            cart,
                            applyingCouponId: state.applyingCouponId,
                            isBusy: state.applyingCoupon,
                          ),
                        ),
                      ),
                  ],
                ),
                  ),
                  if (state.loading)
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        color: context.appTheme.navy,
                        backgroundColor:
                            context.appTheme.navy.withValues(alpha: 0.12),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: context.sp(16),
        color: context.appTheme.black,
      ),
    );
  }

  Widget _infoBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: context.wp(3.5),
        vertical: context.hp(1.4),
      ),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(context.radius(14)),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Colors.orange.shade800,
            size: context.sp(20),
          ),
          SizedBox(width: context.wp(2.5)),
          Expanded(
            child: Text(
              "Only one offer can be applied at a time.",
              style: TextStyle(
                fontSize: context.sp(12.5),
                fontWeight: FontWeight.w500,
                color: Colors.orange.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: context.hp(4),
        horizontal: context.wp(5),
      ),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: context.appTheme.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.local_offer_outlined,
            size: context.sp(40),
            color: context.appTheme.textSecondary.withValues(alpha: 0.6),
          ),
          SizedBox(height: context.hp(1)),
          Text(
            "No vouchers available",
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w600,
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _siteOfferCard(BuildContext context, SiteDiscountModel offer) {
    final theme = context.appTheme;

    final discount = offer.discountType.toUpperCase() == 'PERCENTAGE'
        ? "${offer.discountValue.toStringAsFixed(0)}%"
        : "₹${offer.discountValue.toStringAsFixed(2)}";

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(color: theme.navy, width: 1.2),
        boxShadow: _softShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(context.wp(3.5)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: context.wp(19),
                  padding: EdgeInsets.symmetric(vertical: context.hp(1.4)),
                  decoration: BoxDecoration(
                    color: theme.navy.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          discount,
                          style: TextStyle(
                            fontSize: context.sp(22),
                            fontWeight: FontWeight.w800,
                            color: theme.navy,
                          ),
                        ),
                      ),
                      Text(
                        "OFF",
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          color: theme.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: context.wp(3.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Site offer",
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w700,
                          color: theme.black,
                        ),
                      ),
                      SizedBox(height: context.hp(.6)),
                      _infoRow(
                        context,
                        Icons.location_on_outlined,
                        offer.siteName.isNotEmpty
                            ? offer.siteName
                            : "Selected site",
                      ),
                      SizedBox(height: context.hp(.4)),
                      _infoRow(
                        context,
                        Icons.savings_outlined,
                        "You save ₹${offer.discountAmount.toStringAsFixed(2)}",
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _TicketDivider(notchColor: theme.background),
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(3.5),
              context.hp(1.2),
              context.wp(3.5),
              context.hp(1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Automatically applied for this site",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: context.sp(12),
                      color: theme.textSecondary,
                    ),
                  ),
                ),
                SizedBox(width: context.wp(2)),
                _actionButton(
                  context,
                  label: "Applied",
                  filled: true,
                  applied: true,
                  onPressed: null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _referralCard(
    BuildContext context,
    ApplicableOfferModel referralOffer,
    CartDataModel cart,
  ) {
    final applied = cart.isReferralApplied;
    final title = referralOffer.name.trim().isNotEmpty
        ? referralOffer.name.trim()
        : 'Referral offer';
    final discountText = referralOffer.percentage != null
        ? '${referralOffer.percentage!.toStringAsFixed(0)}% off'
        : referralOffer.amount != null
            ? '₹${referralOffer.amount!.toStringAsFixed(2)} off'
            : referralOffer.discountAmount != null
                ? '₹${referralOffer.discountAmount!.toStringAsFixed(2)} off'
                : null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.wp(4)),
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(
          color: applied ? context.appTheme.primary : context.appTheme.border,
          width: applied ? 1.5 : 1,
        ),
        boxShadow: _softShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(context.wp(2.8)),
            decoration: BoxDecoration(
              color: context.appTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.card_giftcard_rounded,
              color: context.appTheme.primary,
              size: context.sp(22),
            ),
          ),
          SizedBox(width: context.wp(3.5)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(14),
                    fontWeight: FontWeight.w700,
                    color: context.appTheme.black,
                  ),
                ),
                if (discountText != null) ...[
                  SizedBox(height: context.hp(.3)),
                  Text(
                    discountText,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: context.sp(13),
                      color: context.appTheme.primary,
                    ),
                  ),
                ],
                if (referralOffer.minCartValue != null)
                  Padding(
                    padding: EdgeInsets.only(top: context.hp(.3)),
                    child: Text(
                      'Min cart ₹${referralOffer.minCartValue!.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        color: context.appTheme.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: context.wp(2)),
          _actionButton(
            context,
            label: applied ? 'Remove' : 'Apply',
            filled: !applied,
            onPressed: applied
                ? () {
                    context.read<CartBloc>().add(
                      const UpdateCartInstructions(isReferralApplied: false),
                    );
                  }
                : (referralOffer.isUsable == true
                    ? () {
                        context.read<CartBloc>().add(
                          const UpdateCartInstructions(isReferralApplied: true),
                        );
                        context.pop();
                      }
                    : null),
          ),
        ],
      ),
    );
  }

  Widget _voucherCard(
    BuildContext context,
    ApplicableOfferModel offer,
    CartDataModel cart, {
    required String? applyingCouponId,
    required bool isBusy,
  }) {
    final isApplied =
        cart.appliedCouponId != null && cart.appliedCouponId == offer.couponId;

    final isUsable = cart.cartSubTotal >= offer.minOrderValue;
    final shortBy = offer.minOrderValue - cart.cartSubTotal;
    final isThisLoading =
        isBusy && applyingCouponId != null && applyingCouponId == offer.couponId;
    final canTap = !isBusy && (isApplied || isUsable);
    final active = isUsable || isApplied;

    final discount = offer.percentage != null
        ? "${offer.percentage!.toStringAsFixed(0)}%"
        : "₹${(offer.amount ?? 0).toStringAsFixed(2)}";

    final accent = active ? context.appTheme.primary : Colors.grey.shade500;
    final code = offer.uniqueId ?? "";

    final progress = offer.minOrderValue > 0
        ? (cart.cartSubTotal / offer.minOrderValue).toDouble().clamp(0.0, 1.0)
        : 1.0;

    return Container(
      decoration: BoxDecoration(
        color: context.appTheme.white,
        borderRadius: BorderRadius.circular(context.radius(16)),
        border: Border.all(
          color: isApplied ? context.appTheme.primary : context.appTheme.border,
          width: isApplied ? 1.5 : 1,
        ),
        boxShadow: _softShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(context.wp(3.5)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: context.wp(19),
                  padding: EdgeInsets.symmetric(vertical: context.hp(1.4)),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(context.radius(12)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          discount,
                          style: TextStyle(
                            fontSize: context.sp(22),
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                      Text(
                        "OFF",
                        style: TextStyle(
                          fontSize: context.sp(11),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: context.wp(3.5)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.name.isNotEmpty ? offer.name : "Voucher",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(14),
                          fontWeight: FontWeight.w700,
                          color: context.appTheme.black,
                        ),
                      ),
                      if (code.isNotEmpty) ...[
                        SizedBox(height: context.hp(.8)),
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: code));
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text("Code $code copied"),
                                  duration: const Duration(seconds: 1),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(2.5),
                              vertical: context.hp(.5),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.grey.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    code,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: context.sp(12),
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                      color: context.appTheme.black,
                                    ),
                                  ),
                                ),
                                SizedBox(width: context.wp(1.5)),
                                Icon(
                                  Icons.copy_rounded,
                                  size: context.sp(13),
                                  color: context.appTheme.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          _TicketDivider(notchColor: context.appTheme.background),
          Padding(
            padding: EdgeInsets.fromLTRB(
              context.wp(3.5),
              context.hp(1.2),
              context.wp(3.5),
              context.hp(1.5),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow(
                            context,
                            Icons.shopping_bag_outlined,
                            offer.minOrderValue > 0
                                ? "Min order ₹${offer.minOrderValue.toStringAsFixed(2)}"
                                : "No minimum order",
                          ),
                          if (offer.expiryDate != null) ...[
                            SizedBox(height: context.hp(.5)),
                            _infoRow(
                              context,
                              Icons.schedule_rounded,
                              "Valid till ${formatDate(offer.expiryDate)}",
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: context.wp(2)),
                    _actionButton(
                      context,
                      label: isApplied ? "Remove" : "Apply",
                      filled: !isApplied,
                      loading: isThisLoading,
                      onPressed: canTap
                          ? () {
                              if (isApplied) {
                                _popAfterCouponSuccess = false;
                                context.read<CartBloc>().add(
                                  const RemoveCoupon(),
                                );
                              } else {
                                _popAfterCouponSuccess = true;
                                context.read<CartBloc>().add(
                                  ApplyCoupon(
                                    appliedCouponId: offer.couponId ?? "",
                                  ),
                                );
                              }
                            }
                          : null,
                    ),
                  ],
                ),
                if (!isUsable && !isApplied) ...[
                  SizedBox(height: context.hp(1.2)),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 5,
                      backgroundColor: Colors.orange.shade100,
                      valueColor: AlwaysStoppedAnimation(
                        Colors.orange.shade600,
                      ),
                    ),
                  ),
                  SizedBox(height: context.hp(.7)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Add ₹${shortBy.toStringAsFixed(2)} more to unlock",
                      style: TextStyle(
                        fontSize: context.sp(11.5),
                        fontWeight: FontWeight.w600,
                        color: Colors.orange.shade800,
                      ),
                    ),
                  ),
                ],
                if (isApplied) ...[
                  SizedBox(height: context.hp(1)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: context.sp(15),
                          color: context.appTheme.primary,
                        ),
                        SizedBox(width: context.wp(1.5)),
                        Text(
                          "Coupon applied",
                          style: TextStyle(
                            fontSize: context.sp(12),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: context.sp(14),
          color: context.appTheme.textSecondary,
        ),
        SizedBox(width: context.wp(1.5)),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: context.sp(12),
              color: context.appTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionButton(
    BuildContext context, {
    required String label,
    required bool filled,
    required VoidCallback? onPressed,
    bool applied = false,
    bool loading = false,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(context.radius(12)),
    );
    final textStyle = TextStyle(
      fontSize: context.sp(13),
      fontWeight: FontWeight.w600,
    );
    const size = Size(88, 40);

    final child = loading
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: filled || applied ? Colors.white : context.appTheme.primary,
            ),
          )
        : Text(label, maxLines: 1, softWrap: false, style: textStyle);

    if (applied) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: size,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: Colors.green.shade600,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.green.shade600,
          disabledForegroundColor: Colors.white,
          shape: shape,
        ),
        onPressed: null,
        child: child,
      );
    }

    if (filled) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: size,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          backgroundColor: context.appTheme.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade300,
          disabledForegroundColor: Colors.grey.shade600,
          shape: shape,
        ),
        onPressed: loading ? null : onPressed,
        child: child,
      );
    }

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: context.appTheme.primary,
        side: BorderSide(
          color: onPressed == null || loading
              ? Colors.grey.shade300
              : context.appTheme.primary,
        ),
        shape: shape,
      ),
      onPressed: loading ? null : onPressed,
      child: child,
    );
  }

  List<BoxShadow> get _softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}

class _TicketDivider extends StatelessWidget {
  const _TicketDivider({required this.notchColor});

  final Color notchColor;

  @override
  Widget build(BuildContext context) {
    const notch = 16.0;

    return SizedBox(
      height: notch,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: notch),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const dashWidth = 5.0;
                const dashGap = 4.0;
                final count = (constraints.maxWidth / (dashWidth + dashGap))
                    .floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    count,
                    (_) => Container(
                      width: dashWidth,
                      height: 1.2,
                      color: Colors.grey.withValues(alpha: 0.35),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: -notch / 2,
            child: Container(
              width: notch,
              height: notch,
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -notch / 2,
            child: Container(
              width: notch,
              height: notch,
              decoration: BoxDecoration(
                color: notchColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}