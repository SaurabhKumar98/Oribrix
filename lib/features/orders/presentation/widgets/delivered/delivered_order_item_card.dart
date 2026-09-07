import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/orders/domain/models/delivered/delivered_order_response_model.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_bloc.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_event.dart';
import 'package:housizy/features/orders/presentation/bloc/delivered/delivered_order_state.dart';

class DeliveredOrderItemCard extends StatelessWidget {
  final DeliveredOrderItemData item;

  const DeliveredOrderItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DeliveredOrderBloc, DeliveredOrderState>(
      buildWhen: (previous, current) {
        return previous.ratings[item.vendorProductId] !=
                current.ratings[item.vendorProductId] ||
            previous.comments[item.vendorProductId] !=
                current.comments[item.vendorProductId];
      },
      builder: (context, state) {
        final rating = state.ratings[item.vendorProductId] ?? item.rating;

        final comment = state.comments[item.vendorProductId] ?? item.comment;

        final hasExistingRating = item.rating > 0;

        final hasExistingComment = item.comment.trim().isNotEmpty;

        final isAlreadyReviewed = hasExistingRating || hasExistingComment;
        return Container(
          padding: EdgeInsets.all(context.wp(4)),
          decoration: BoxDecoration(
            color: context.appTheme.white,
            borderRadius: BorderRadius.circular(context.radius(16)),
            boxShadow: [
              BoxShadow(
                offset: Offset(0, 4),
                color: context.appTheme.shadow.withValues(alpha: 0.05),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: context.wp(21),
                    height: context.wp(21),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(context.radius(12)),
                      border: Border.all(
                        color: context.appTheme.border,
                        width: 0.5,
                      ),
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
                          item.productName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: context.sp(14),
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            color: context.appTheme.textPrimary,
                          ),
                        ),

                        SizedBox(height: context.hp(1)),

                        // Rating
                        Row(
                          children: List.generate(5, (index) {
                            final starNumber = index + 1;

                            return GestureDetector(
                              onTap: isAlreadyReviewed
                                  ? null
                                  : () {
                                      context.read<DeliveredOrderBloc>().add(
                                        DeliveredRatingChanged(
                                          vendorProductId: item.vendorProductId,
                                          rating: starNumber,
                                        ),
                                      );
                                    },
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: context.wp(0.8),
                                ),
                                child: Icon(
                                  starNumber <= rating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  size: context.sp(25),
                                  color: context.appTheme.warning,
                                ),
                              ),
                            );
                          }),
                        ),

                        SizedBox(height: context.hp(0.5)),

                        if (!isAlreadyReviewed) ...[
                          TextField(
                            maxLines: 1,
                            maxLength: 50,
                            controller: TextEditingController.fromValue(
                              TextEditingValue(
                                text: comment,
                                selection: TextSelection.collapsed(
                                  offset: (comment).length,
                                ),
                              ),
                            ),
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(50),
                            ],
                            onChanged: (value) {
                              context.read<DeliveredOrderBloc>().add(
                                DeliveredCommentChanged(
                                  vendorProductId: item.vendorProductId,
                                  comment: value,
                                ),
                              );
                            },
                            decoration: InputDecoration(
                              counterText: '',
                              hintText: 'Write a comment (optional)',
                              hintStyle: TextStyle(
                                fontSize: context.sp(12),
                                color: context.appTheme.textSecondary,
                              ),
                              contentPadding: EdgeInsets.only(
                                top: context.hp(0.1),
                                bottom: context.hp(0.2),
                              ),
                              border: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: context.appTheme.border,
                                ),
                              ),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: context.appTheme.border,
                                  width: 0.5,
                                ),
                              ),
                              focusedBorder: UnderlineInputBorder(
                                borderSide: BorderSide(
                                  color: context.appTheme.primary,
                                  width: 1,
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: context.hp(0.5)),

                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${(comment).length}/50',
                              style: TextStyle(
                                fontSize: context.sp(10),
                                fontWeight: FontWeight.w500,
                                color: context.appTheme.primary,
                              ),
                            ),
                          ),
                        ] else if (hasExistingComment) ...[
                          SizedBox(height: context.hp(0.8)),

                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: context.wp(3),
                              vertical: context.hp(1),
                            ),
                            decoration: BoxDecoration(
                              color: context.appTheme.background,
                              borderRadius: BorderRadius.circular(
                                context.radius(8),
                              ),
                            ),
                            child: Text(
                              comment.trim(),
                              style: TextStyle(
                                fontSize: context.sp(12),
                                height: 1.4,
                                color: context.appTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
