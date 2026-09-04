import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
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
}) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        padding: EdgeInsets.all(context.radius(12)),
        decoration: BoxDecoration(
          color: context.appTheme.white,
          borderRadius: BorderRadius.circular(context.radius(15)),
          border: Border.all(color: context.appTheme.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: context.wp(19),
                  height: context.wp(19),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: context.appTheme.border,
                      width: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(context.radius(15)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(context.radius(15)),
                    child: AppCachedImage(imageUrl: item.image),
                  ),
                ),

                SizedBox(height: context.hp(0.6)),

                isExpressDelivery && item.isExpressEligible
                    ? Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: context.wp(2),
                          vertical: context.hp(0.4),
                        ),
                        decoration: BoxDecoration(
                          color: context.appTheme.warning.withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(
                            context.radius(20),
                          ),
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
                      )
                    : SizedBox(),
              ],
            ),

            SizedBox(width: context.wp(3)),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: context.wp(1)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: context.hp(.4)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: context.sp(13),
                                fontWeight: FontWeight.w600,
                                color: context.appTheme.black,
                              ),
                            ),

                            SizedBox(height: context.hp(1)),

                            InkWell(
                              borderRadius: BorderRadius.circular(
                                context.radius(30),
                              ),
                              onTap: () => showPriceBreakdown(context, item),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(3),
                                  vertical: context.hp(.5),
                                ),
                                decoration: BoxDecoration(
                                  color: context.appTheme.success.withValues(
                                    alpha: .12,
                                  ),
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
                                        fontSize: context.sp(11),
                                        fontWeight: FontWeight.w700,
                                        color: context.appTheme.success,
                                      ),
                                    ),
                                    SizedBox(width: context.wp(1)),
                                    Icon(
                                      Icons.info_outline,
                                      color: context.appTheme.success,
                                      size: context.sp(13),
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
                        SizedBox(height: context.hp(3)),

                        SizedBox(
                          width: context.wp(24),
                          child: BlocBuilder<CartBloc, CartState>(
                            bloc: bloc,
                            builder: (context, state) {
                              final isLoading =
                                  state.updatingCartItemId == item.cartItemId;

                              return Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: context.wp(3),
                                  vertical: context.hp(.5),
                                ),
                                decoration: BoxDecoration(
                                  color: context.appTheme.border.withValues(
                                    alpha: 0.5,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    context.radius(30),
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        height: context.hp(3.8),
                                        child: Center(
                                          child: SizedBox(
                                            width: context.wp(4),
                                            height: context.wp(4),
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: context.appTheme.primary,
                                            ),
                                          ),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          GestureDetector(
                                            onTap: () => bloc.add(
                                              CartQuantityDecreased(
                                                item.productId,
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.remove,
                                              size: context.sp(15),
                                            ),
                                          ),

                                          Text(
                                            "${item.quantity}",
                                            style: TextStyle(
                                              fontSize: context.sp(15),
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),

                                          GestureDetector(
                                            onTap: () => bloc.add(
                                              CartQuantityIncreased(
                                                item.productId,
                                              ),
                                            ),
                                            child: Icon(
                                              Icons.add,
                                              size: context.sp(15),
                                            ),
                                          ),
                                        ],
                                      ),
                              );
                            },
                          ),
                        ),

                        SizedBox(height: context.hp(1.2)),

                        SizedBox(
                          width: context.wp(24),
                          child: Center(
                            child: Text(
                              "₹${item.totalAmount.toString()}",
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
      Positioned(
        top: 0,
        right: 0,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(context.radius(15)),
              bottomLeft: Radius.circular(context.radius(18)),
            ),
            onTap: () {
              bloc.add(CartItemRemoved(item.cartItemId));
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(.7),
              ),
              decoration: BoxDecoration(
                color: context.appTheme.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(context.radius(15)),
                  bottomLeft: Radius.circular(context.radius(18)),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    size: context.sp(14),
                    color: Colors.red,
                  ),
                  SizedBox(width: context.wp(1)),
                  Text(
                    "Remove",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w700,
                      fontSize: context.sp(11),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
