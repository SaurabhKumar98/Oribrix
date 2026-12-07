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
  final theme = context.appTheme;
  final radius = context.radius(16);

  final stockQuantity = item.stockQuantity;
  final canIncrease = item.quantity < stockQuantity;
  final canDecrease = item.quantity > 0;
  final hasError = item.issueMessage.isNotEmpty;

  final total = item.totalAmount;
  final totalText = '₹${total.toStringAsFixed(2)}';

  Widget chip({
    required Color color,
    required Widget child,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.radius(8)),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.wp(2),
          vertical: context.hp(0.3),
        ),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(context.radius(8)),
        ),
        child: child,
      ),
    );
  }

  Widget stepperButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Padding(
        padding: EdgeInsets.all(context.wp(1.3)),
        child: Icon(
          icon,
          size: context.sp(17),
          color: enabled ? theme.navy : theme.disabledText,
        ),
      ),
    );
  }

  Widget image() {
    final photo = AppCachedImage(imageUrl: item.image);

    return Container(
      width: context.wp(18),
      height: context.wp(18),
      decoration: BoxDecoration(
        color: theme.background,
        borderRadius: BorderRadius.circular(context.radius(12)),
        border: Border.all(color: theme.border.withValues(alpha: 0.6), width: 0.8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(context.radius(12)),
        child: hasError
            ? ColorFiltered(
                colorFilter: const ColorFilter.matrix([
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0, 0, 0, 1, 0,
                ]),
                child: photo,
              )
            : photo,
      ),
    );
  }

  Widget stepper() {
    return BlocBuilder<CartBloc, CartState>(
      bloc: bloc,
      builder: (context, state) {
        final isLoading = state.updatingCartItemId == item.cartItemId ||
            state.updatingCartItemId == item.productId;

        return Container(
          height: context.hp(3.9),
          padding: EdgeInsets.symmetric(horizontal: context.wp(0.8)),
          decoration: BoxDecoration(
            color: theme.navy.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(context.radius(30)),
            border: Border.all(color: theme.navy.withValues(alpha: 0.35)),
          ),
          child: isLoading
              ? SizedBox(
                  width: context.wp(22),
                  child: Center(
                    child: SizedBox(
                      width: context.wp(3.8),
                      height: context.wp(3.8),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.navy,
                      ),
                    ),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    stepperButton(
                      icon: Icons.remove_rounded,
                      enabled: canDecrease,
                      onTap: () {
                        if (!canDecrease) {
                          return;
                        }

                        bloc.add(CartQuantityDecreased(item.productId));
                      },
                    ),
                    SizedBox(
                      width: context.wp(7),
                      child: Text(
                        '${item.quantity}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: context.sp(13.5),
                          fontWeight: FontWeight.w800,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                    stepperButton(
                      icon: Icons.add_rounded,
                      enabled: canIncrease,
                      onTap: () {
                        if (!canIncrease) {
                          AppToast.info(
                            context,
                            'Only $stockQuantity units are available right now.',
                          );
                          return;
                        }

                        bloc.add(CartQuantityIncreased(item.productId));
                      },
                    ),
                  ],
                ),
        );
      },
    );
  }

  return SwipeToDeleteCard(
    radius: radius,
    onDelete: () {
      onItemRemoved();

      bloc.add(CartItemRemoved(item.cartItemId));
    },
    child: Container(
      padding: EdgeInsets.all(context.wp(2.8)),
      decoration: BoxDecoration(
        color: theme.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: hasError
              ? theme.error.withValues(alpha: 0.5)
              : theme.border.withValues(alpha: 0.6),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              image(),
              SizedBox(width: context.wp(3)),
              Expanded(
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
                          fontSize: context.sp(13),
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: theme.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(height: context.hp(0.5)),
                    Wrap(
                      spacing: context.wp(1.8),
                      runSpacing: context.hp(0.4),
                      children: [
                        chip(
                          color: theme.success,
                          onTap: () => showPriceBreakdown(context, item),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Price details',
                                style: TextStyle(
                                  fontSize: context.sp(10),
                                  fontWeight: FontWeight.w700,
                                  color: theme.success,
                                ),
                              ),
                              SizedBox(width: context.wp(0.8)),
                              Icon(
                                Icons.info_outline_rounded,
                                size: context.sp(11),
                                color: theme.success,
                              ),
                            ],
                          ),
                        ),
                        if (item.isRfqItem)
                          chip(
                            color: theme.primary,
                            child: Text(
                              'RFQ Price Applied',
                              style: TextStyle(
                                fontSize: context.sp(10),
                                fontWeight: FontWeight.w700,
                                color: theme.primary,
                              ),
                            ),
                          ),
                        if (isExpressDelivery && item.isExpressEligible)
                          chip(
                            color: theme.warning,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.flash_on_rounded,
                                  size: context.sp(11),
                                  color: theme.warning,
                                ),
                                SizedBox(width: context.wp(0.5)),
                                Text(
                                  'Express',
                                  style: TextStyle(
                                    fontSize: context.sp(10),
                                    fontWeight: FontWeight.w700,
                                    color: theme.warning,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: context.hp(0.9)),
                    Row(
                      children: [
                        Text(
                          totalText,
                          style: TextStyle(
                            fontSize: context.sp(15.5),
                            fontWeight: FontWeight.w800,
                            color: theme.textPrimary,
                          ),
                        ),
                        const Spacer(),
                        stepper(),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasError) ...[
            SizedBox(height: context.hp(0.9)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(2.5),
                vertical: context.hp(0.6),
              ),
              decoration: BoxDecoration(
                color: theme.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(context.radius(10)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: context.sp(14),
                    color: theme.error,
                  ),
                  SizedBox(width: context.wp(1.5)),
                  Expanded(
                    child: Text(
                      item.issueMessage,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(10.5),
                        fontWeight: FontWeight.w600,
                        color: theme.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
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