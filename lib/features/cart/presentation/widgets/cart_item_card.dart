import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/domain/models/cart_response_model.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_state.dart';

Widget cartItemCard(
  BuildContext context, {
  required CartItemModel item,
  required CartBloc bloc,
}) {
  return Container(
    padding: EdgeInsets.all(context.wp(4)),
    decoration: BoxDecoration(
      color: context.appTheme.white,
      borderRadius: BorderRadius.circular(context.radius(28)),
      border: Border.all(color: context.appTheme.border),
    ),
    child: Row(
      children: [
        Container(
          width: context.wp(19),
          height: context.wp(19),
          decoration: BoxDecoration(
            border: Border.all(color: context.appTheme.border, width: 0.5),
            borderRadius: BorderRadius.circular(context.radius(20)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(context.radius(20)),
            child: Image.network(
              item.image,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported_outlined),
            ),
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(15),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.black,
                ),
              ),

              SizedBox(height: context.hp(0.8)),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(3),
                  vertical: context.hp(0.5),
                ),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(context.radius(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      color: Colors.orange,
                      size: context.sp(13),
                    ),
                    SizedBox(width: context.wp(1)),
                    Text(
                      'Stock: ${item.stockQuantity}',
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w700,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        SizedBox(width: context.wp(3)),

        Column(
          children: [
            BlocBuilder<CartBloc, CartState>(
              bloc: bloc,
              builder: (context, state) {
                final isLoading = state.updatingCartItemId == item.cartItemId;

                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(3),
                    vertical: context.hp(0.5),
                  ),
                  decoration: BoxDecoration(
                    color: context.appTheme.border,
                    borderRadius: BorderRadius.circular(context.radius(30)),
                  ),
                  child: isLoading
                      ? SizedBox(
                          width: context.wp(20),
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
                          children: [
                            GestureDetector(
                              onTap: () {
                                bloc.add(
                                  CartQuantityDecreased(item.cartItemId),
                                );
                              },
                              child: Icon(Icons.remove, size: context.sp(15)),
                            ),

                            SizedBox(width: context.wp(3)),

                            Text(
                              '${item.quantity}',
                              style: TextStyle(
                                fontSize: context.sp(15),
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            SizedBox(width: context.wp(3)),

                            GestureDetector(
                              onTap: () {
                                bloc.add(
                                  CartQuantityIncreased(item.cartItemId),
                                );
                              },
                              child: Icon(Icons.add, size: context.sp(15)),
                            ),
                          ],
                        ),
                );
              },
            ),
            SizedBox(height: context.hp(1.5)),

            Text(
              '₹${item.totalAmount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: context.sp(16),
                fontWeight: FontWeight.w700,
                color: Colors.teal,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
