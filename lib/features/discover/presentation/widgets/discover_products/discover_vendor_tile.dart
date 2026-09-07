// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/router/app_routes.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/features/discover/domain/models/discover_products/discover_product_model.dart';

// Widget discoverVendorTile(
//   BuildContext context,
//   WarehouseModel warehouse,
// ) {
//   return InkWell(
//     onTap: () {
//       context.push(
//         AppRoutes.productDetails,
//         extra: {
//           'productId': warehouse.listingId,
//         },
//       );
//     },
//     child: Padding(
//       padding: EdgeInsets.symmetric(vertical: context.hp(1)),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   warehouse.vendorName,
//                   style: TextStyle(
//                     fontSize: context.sp(15),
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),

//                 SizedBox(height: context.hp(0.4)),

//                 Text(
//                   warehouse.warehouseName,
//                   style: TextStyle(
//                     fontSize: context.sp(13),
//                     fontWeight: FontWeight.w600,
//                     color: context.appTheme.textPrimary,
//                   ),
//                 ),

//                 SizedBox(height: context.hp(0.3)),

//                 Text(
//                   warehouse.warehouseAddress,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     fontSize: context.sp(12),
//                     fontWeight: FontWeight.w500,
//                     color: Colors.blueGrey,
//                   ),
//                 ),

//                 SizedBox(height: context.hp(0.4)),

//                 Text(
//                   'Stock: ${warehouse.stockQuantity} • Min Qty: ${warehouse.minOrderQuantity}',
//                   style: TextStyle(
//                     fontSize: context.sp(12),
//                     fontWeight: FontWeight.w500,
//                     color: Colors.green.shade700,
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           SizedBox(width: context.wp(3)),

//           Row(
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     '₹${warehouse.sellingPrice.toStringAsFixed(0)}',
//                     style: TextStyle(
//                       fontSize: context.sp(16),
//                       fontWeight: FontWeight.bold,
//                       color: const Color(0xFF11A8FD),
//                     ),
//                   ),

//                   Text(
//                     '₹${warehouse.mrp.toStringAsFixed(0)}',
//                     style: TextStyle(
//                       decoration: TextDecoration.lineThrough,
//                       color: Colors.grey,
//                       fontSize: context.sp(13),
//                     ),
//                   ),
//                 ],
//               ),

//               SizedBox(width: context.wp(3)),

//               Icon(
//                 Icons.arrow_forward_ios_rounded,
//                 size: context.sp(16),
//                 color: Colors.grey.withValues(alpha: 0.6),
//               ),
//             ],
//           ),
//         ],
//       ),
//     ),
//   );
// }