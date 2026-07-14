import 'package:flutter/material.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:housizy/features/cart/presentation/bloc/cart_event.dart';

Widget cartItemCard(
  BuildContext context, {
  required dynamic item,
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
            image: DecorationImage(
              image: AssetImage(item.image),
              fit: BoxFit.cover,
            ),
          ),
        ),

        SizedBox(width: context.wp(4)),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  fontSize: context.sp(16),
                  fontWeight: FontWeight.w700,
                  color: context.appTheme.black,
                ),
              ),

              SizedBox(height: context.hp(0.3)),

              Text(
                item.subtitle,
                style: TextStyle(
                  fontSize: context.sp(12),
                  fontWeight: FontWeight.w500,
                  color: context.appTheme.textSecondary,
                ),
              ),

              SizedBox(height: context.hp(0.8)),

              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.wp(3),
                  vertical: context.hp(0.5),
                ),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(context.radius(30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: Colors.orangeAccent,
                      size: context.sp(13),
                    ),

                    SizedBox(width: context.wp(1)),

                    Text(
                      item.site,
                      style: TextStyle(
                        fontSize: context.sp(11),
                        fontWeight: FontWeight.w700,
                        color: Colors.orangeAccent,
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
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(3),
                vertical: context.hp(0.5),
              ),
              decoration: BoxDecoration(
                color: context.appTheme.border,
                borderRadius: BorderRadius.circular(context.radius(30)),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      bloc.add(CartQuantityDecreased(item.id));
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
                      bloc.add(CartQuantityIncreased(item.id));
                    },
                    child: Icon(Icons.add, size: context.sp(15)),
                  ),
                ],
              ),
            ),

            SizedBox(height: context.hp(1.5)),

            Text(
              '₹${item.price}',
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
