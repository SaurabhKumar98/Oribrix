import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_bloc.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_event.dart';
import 'package:housizy/features/profile/presentation/bloc/rfq/rfq_state.dart';
import 'package:housizy/features/profile/presentation/widgets/rfq/build_section_card.dart';

Widget buildAddedItemsCard(BuildContext context, RfqState state) {
  void removeItem(int index) {
    context.read<RfqBloc>().add(RemoveRfqItem(index));
  }

  return buildSectionCard(
    context,

    icon: Icons.shopping_bag_outlined,

    title: 'Added Items (${state.addedItems.length})',

    child: Column(
      children: List.generate(state.addedItems.length, (index) {
        final item = state.addedItems[index];

        return Container(
          margin: EdgeInsets.only(
            bottom: index == state.addedItems.length - 1 ? 0 : context.hp(1),
          ),

          padding: EdgeInsets.all(context.wp(3.5)),

          decoration: BoxDecoration(
            color: context.appTheme.background,

            borderRadius: BorderRadius.circular(context.radius(16)),

            border: Border.all(color: context.appTheme.border),
          ),

          child: Row(
            children: [
              Container(
                height: context.wp(14),
                width: context.wp(14),

                decoration: BoxDecoration(
                  color: context.appTheme.primary.withValues(alpha: 0.08),

                  borderRadius: BorderRadius.circular(context.radius(12)),
                  border: Border.all(color: context.appTheme.border),
                ),

                child: ClipRRect(
                  borderRadius: BorderRadius.circular(context.radius(12)),
                  child: AppCachedImage(imageUrl: item.image),
                ),
              ),

              SizedBox(width: context.wp(3)),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      item.productName.toString(),

                      maxLines: 2,

                      overflow: TextOverflow.ellipsis,

                      style: TextStyle(
                        fontSize: context.sp(13),
                        fontWeight: FontWeight.w600,
                        color: context.appTheme.textPrimary,
                      ),
                    ),

                    SizedBox(height: context.hp(0.6)),

                    Row(
                      children: [
                        Icon(
                          Icons.format_list_numbered,
                          size: context.sp(13),
                          color: context.appTheme.textSecondary,
                        ),

                        SizedBox(width: context.wp(1)),

                        Text(
                          'Quantity: ${item.quantity} ${item.unit.isNotEmpty && item.quantity > 1 ? '${item.unit}s' : item.unit}',

                          style: TextStyle(
                            fontSize: context.sp(11),
                            fontWeight: FontWeight.w600,
                            color: context.appTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              IconButton(
                onPressed: () {
                  removeItem(index);
                },

                icon: Icon(Icons.delete_outline, color: context.appTheme.error),
              ),
            ],
          ),
        );
      }),
    ),
  );
}
