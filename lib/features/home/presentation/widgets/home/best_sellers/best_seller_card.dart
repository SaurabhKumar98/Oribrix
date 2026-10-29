// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/router/app_routes.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/core/utils/app_add_button.dart';
// import 'package:housizy/core/utils/app_cached_image.dart';
// import 'package:housizy/features/cart/presentation/cubit/cart_summary_cubit.dart';
// import 'package:housizy/features/home/domain/models/home/best_sellers_response_model.dart';
// import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
// import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';

// class BestSellerCard extends StatelessWidget {
//   final BestSellerProduct product;
//   final int? itemCount;
//   final bool isQuantityLoading;
//   final VoidCallback? onTap;
//   final VoidCallback? onIncrement;
//   final VoidCallback? onDecrement;

//   const BestSellerCard({
//     super.key,
//     required this.product,
//     required this.itemCount,
//     required this.isQuantityLoading,
//     required this.onTap,
//     required this.onIncrement,
//     required this.onDecrement,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final rating = double.tryParse(product.rating.toString()) ?? 0;

//     return InkWell(
//       borderRadius: BorderRadius.circular(context.radius(18)),
//       onTap: () async {
//         final result = await context.push(
//           AppRoutes.productDetails,
//           extra: {'productId': product.productId},
//         );

//         debugPrint('PRODUCT DETAILS RESULT: $result');

//         if (!context.mounted || result is! Map) {
//           return;
//         }

//         final productId = result['productId']?.toString();
//         final itemCountValue = result['itemCount'];

//         final itemCount = itemCountValue is num
//             ? itemCountValue.toInt()
//             : int.tryParse(itemCountValue?.toString() ?? '');

//         debugPrint('RETURNED PRODUCT ID: $productId');
//         debugPrint('RETURNED ITEM COUNT: $itemCount');

//         if (productId == null) {
//           return;
//         }

//         context.read<HomeBloc>().add(
//           BestSellerItemCountUpdated(
//             productId: productId,
//             itemCount: itemCount ?? 0,
//           ),
//         );

//         context.read<HomeBloc>().add(
//           HomeProductItemCountUpdated(
//             productId: productId,
//             itemCount: itemCount ?? 0,
//           ),
//         );

//         await context.read<CartSummaryCubit>().refresh();
//       },
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Stack(
//             clipBehavior: Clip.none,
//             children: [
//               Container(
//                 width: double.infinity,
//                 height: context.hp(13),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(context.radius(10)),
//                   boxShadow: [
//                     BoxShadow(
//                       color: context.appTheme.black.withValues(alpha: 0.08),
//                       blurRadius: 8,
//                       spreadRadius: 1,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 clipBehavior: Clip.antiAlias,
//                 child: AppCachedImage(
//                   imageUrl: product.thumbnail,
//                   width: double.infinity,
//                   height: double.infinity,
//                   fit: BoxFit.cover,
//                 ),
//               ),
//               Positioned(
//                 right: context.wp(1),
//                 bottom: context.hp(0.5),
//                 child: AppAddButton(
//                   isLoading: isQuantityLoading,
//                   stockQuantity: product.stockQuantity,
//                   itemCount: itemCount ?? product.itemCount,
//                   onTap: onTap,
//                   onIncrement: onIncrement,
//                   onDecrement: onDecrement,
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: context.hp(1)),

//           Row(
//             children: [
//               if (rating > 0) ...[
//                 Icon(
//                   Icons.star_rounded,
//                   size: context.sp(14),
//                   color: context.appTheme.warning,
//                 ),
//                 SizedBox(width: context.wp(0.8)),
//                 Text(
//                   rating.toStringAsFixed(1),
//                   style: TextStyle(
//                     fontSize: context.sp(10.5),
//                     fontWeight: FontWeight.w700,
//                     color: context.appTheme.textPrimary,
//                   ),
//                 ),
//                 SizedBox(width: context.wp(2)),
//               ],
//               Icon(
//                 Icons.verified_rounded,
//                 size: context.sp(14),
//                 color: context.appTheme.primary,
//               ),
//               SizedBox(width: context.wp(0.8)),
//               Expanded(
//                 child: Text(
//                   product.brandName,
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     fontSize: context.sp(10),
//                     fontWeight: FontWeight.w600,
//                     color: context.appTheme.textSecondary,
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: context.hp(0.25)),

//           Text(
//             product.name,
//             maxLines: 2,
//             overflow: TextOverflow.ellipsis,
//             style: TextStyle(
//               fontSize: context.sp(10),
//               height: 1.2,
//               fontWeight: FontWeight.w600,
//               color: context.appTheme.textPrimary,
//             ),
//           ),

//           SizedBox(height: context.hp(0.25)),

//           product.sellingPrice.toString().length > 4
//               ? Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       '₹${product.sellingPrice}',
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: TextStyle(
//                         fontSize: context.sp(15.5),
//                         fontWeight: FontWeight.bold,
//                         color: context.appTheme.primary,
//                       ),
//                     ),
//                     if (product.mrp != product.sellingPrice)
//                       Text(
//                         '₹${product.mrp}',
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontSize: context.sp(11.5),
//                           fontWeight: FontWeight.w500,
//                           color: context.appTheme.textSecondary,
//                           decoration: TextDecoration.lineThrough,
//                           decorationColor: context.appTheme.textSecondary,
//                         ),
//                       ),
//                   ],
//                 )
//               : Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Flexible(
//                       child: Text(
//                         '₹${product.sellingPrice}',
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontSize: context.sp(15.5),
//                           fontWeight: FontWeight.bold,
//                           color: context.appTheme.primary,
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: context.wp(2)),
//                     Flexible(
//                       child: Text(
//                         '₹${product.mrp}',
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontSize: context.sp(11.5),
//                           fontWeight: FontWeight.w500,
//                           color: context.appTheme.textSecondary,
//                           decoration: TextDecoration.lineThrough,
//                           decorationColor: context.appTheme.textSecondary,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//         ],
//       ),
//     );
//   }
// }
