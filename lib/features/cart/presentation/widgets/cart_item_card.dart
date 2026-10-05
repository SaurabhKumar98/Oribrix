import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';
import 'package:housizy/features/cart/presentation/widgets/price_breakdown.dart';

Widget cartItemCard(
  BuildContext context, {
  required bool isExpressDelivery,
  required CartItemModel item,
  required CartBloc bloc,
  required VoidCallback onItemRemoved,
}) {
  final radius = context.radius(20);

  final stockQuantity = item.stockQuantity;
  final canIncrease = item.quantity < stockQuantity;
  final canDecrease = item.quantity > 0;
  final hasError = item.errorMessage.trim().isNotEmpty;

  return Column(
    children: [
      SwipeToDeleteCard(
        radius: radius,
        onDelete: () {
          onItemRemoved();

          bloc.add(CartItemRemoved(item.cartItemId));
        },
        child: Container(
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: context.appTheme.border),
          ),
          child: Container(
            padding: EdgeInsets.all(context.radius(12)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              color: hasError
                  ? context.appTheme.textPrimary.withValues(alpha: 0.2)
                  : context.appTheme.white,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: context.wp(15),
                      height: context.wp(15),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: context.appTheme.border,
                          width: 0.5,
                        ),
                        borderRadius: BorderRadius.circular(context.radius(15)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(context.radius(15)),
                        child: hasError
                            ? ColorFiltered(
                                colorFilter: const ColorFilter.matrix([
                                  0.2126,
                                  0.7152,
                                  0.0722,
                                  0,
                                  0,
                                  0.2126,
                                  0.7152,
                                  0.0722,
                                  0,
                                  0,
                                  0.2126,
                                  0.7152,
                                  0.0722,
                                  0,
                                  0,
                                  0,
                                  0,
                                  0,
                                  1,
                                  0,
                                ]),
                                child: AppCachedImage(imageUrl: item.image),
                              )
                            : AppCachedImage(imageUrl: item.image),
                      ),
                    ),
                    SizedBox(height: context.hp(0.6)),
                    if (isExpressDelivery && item.isExpressEligible)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.4),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.warning.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(radius),
                          border: Border.all(
                            color: context.appTheme.border.withValues(
                              alpha: 0.35,
                            ),
                            width: 0.7,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.flash_on_rounded,
                              size: context.sp(12),
                              color: context.appTheme.warning,
                            ),
                            SizedBox(width: context.wp(0.6)),
                            Text(
                              'Express',
                              style: TextStyle(
                                fontSize: context.sp(10),
                                fontWeight: FontWeight.w600,
                                color: context.appTheme.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                SizedBox(width: context.wp(3)),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: context.wp(0.5)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: context.hp(.4)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () async {
                                    await context.push(
                                      AppRoutes.productDetails,
                                      extra: {'productId': item.productId},
                                    );

                                    if (!context.mounted) {
                                      return;
                                    }

                                    context.read<CartBloc>().add(
                                      const CartInitialLoaded(),
                                    );
                                  },
                                  child: Text(
                                    item.productName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: context.sp(11),
                                      fontWeight: FontWeight.w600,
                                      color: context.appTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                SizedBox(height: context.hp(1)),
                                InkWell(
                                  borderRadius: BorderRadius.circular(
                                    context.radius(30),
                                  ),
                                  onTap: () =>
                                      showPriceBreakdown(context, item),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.wp(3),
                                      vertical: context.hp(.5),
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.appTheme.success
                                          .withValues(alpha: .12),
                                      borderRadius: BorderRadius.circular(
                                        context.radius(30),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          item.priceType,
                                          style: TextStyle(
                                            fontSize: context.sp(10),
                                            fontWeight: FontWeight.w600,
                                            color: context.appTheme.success,
                                          ),
                                        ),
                                        SizedBox(width: context.wp(1)),
                                        Icon(
                                          Icons.info_outline,
                                          color: context.appTheme.success,
                                          size: context.sp(12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: context.wp(2)),
                        Column(
                          children: [
                            SizedBox(height: context.hp(1)),
                            SizedBox(
                              width: context.wp(25),
                              child: BlocBuilder<CartBloc, CartState>(
                                bloc: bloc,
                                builder: (context, state) {
                                  final isLoading =
                                      state.updatingCartItemId ==
                                      item.cartItemId;

                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: context.wp(3),
                                      vertical: context.hp(.8),
                                    ),
                                    decoration: BoxDecoration(
                                      color: context.appTheme.border.withValues(
                                        alpha: 0.5,
                                      ),
                                      borderRadius: BorderRadius.circular(
                                        context.radius(radius),
                                      ),
                                    ),
                                    child: isLoading
                                        ? SizedBox(
                                            height: context.hp(3.8),
                                            child: Center(
                                              child: SizedBox(
                                                width: context.wp(4),
                                                height: context.wp(4),
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: context
                                                          .appTheme
                                                          .primary,
                                                    ),
                                              ),
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  if (!canDecrease) {
                                                    return;
                                                  }

                                                  bloc.add(
                                                    CartQuantityDecreased(
                                                      item.productId,
                                                    ),
                                                  );
                                                },
                                                child: Icon(
                                                  Icons.remove,
                                                  size: context.sp(18),
                                                  color: canDecrease
                                                      ? context
                                                            .appTheme
                                                            .textPrimary
                                                      : context
                                                            .appTheme
                                                            .disabledText,
                                                ),
                                              ),
                                              Text(
                                                '${item.quantity}',
                                                style: TextStyle(
                                                  fontSize: context.sp(13),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  if (!canIncrease) {
                                                    AppToast.info(
                                                      context,
                                                      'Only $stockQuantity units are available right now.',
                                                    );
                                                    return;
                                                  }

                                                  bloc.add(
                                                    CartQuantityIncreased(
                                                      item.productId,
                                                    ),
                                                  );
                                                },
                                                child: Icon(
                                                  Icons.add,
                                                  size: context.sp(18),
                                                  color: canIncrease
                                                      ? context
                                                            .appTheme
                                                            .textPrimary
                                                      : context
                                                            .appTheme
                                                            .disabledText,
                                                ),
                                              ),
                                            ],
                                          ),
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: context.hp(1)),
                            SizedBox(
                              width: context.wp(24),
                              child: Center(
                                child: Text(
                                  '₹${item.totalAmount}',
                                  style: TextStyle(
                                    fontSize: context.sp(15),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.teal,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      if (hasError) ...[
        SizedBox(height: context.hp(0.25)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: context.sp(15),
              color: context.appTheme.error,
            ),
            SizedBox(width: context.wp(1)),
            Expanded(
              child: Text(
                item.errorMessage.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.error,
                ),
              ),
            ),
          ],
        ),
      ],
    ],
  );
}

class SwipeToDeleteCard extends StatefulWidget {
  const SwipeToDeleteCard({
    super.key,
    required this.child,
    required this.onDelete,
    this.deleteWidth = 64,
    this.radius = 15,
  });

  final Widget child;
  final VoidCallback onDelete;
  final double deleteWidth;
  final double radius;

  @override
  State<SwipeToDeleteCard> createState() => _SwipeToDeleteCardState();
}

class _SwipeToDeleteCardState extends State<SwipeToDeleteCard> {
  double _offset = 0;

  bool get _isOpened => _offset > widget.deleteWidth / 2;

  void _close() {
    setState(() => _offset = 0);
  }

  void _open() {
    setState(() => _offset = widget.deleteWidth);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Positioned.fill(
            child: Container(
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                color: context.appTheme.error.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(widget.radius),
              ),
              child: SizedBox(
                width: widget.deleteWidth,
                height: double.infinity,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      widget.onDelete();
                      _close();
                    },
                    child: Center(
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: context.appTheme.white,
                        size: context.sp(22),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            transform: Matrix4.translationValues(-_offset, 0, 0),
            child: GestureDetector(
              onHorizontalDragUpdate: (details) {
                final newOffset = _offset - details.delta.dx;

                setState(() {
                  _offset = newOffset.clamp(0.0, widget.deleteWidth);
                });
              },
              onHorizontalDragEnd: (_) {
                if (_isOpened) {
                  _open();
                } else {
                  _close();
                }
              },
              onTap: () {
                if (_isOpened) {
                  _close();
                }
              },
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
