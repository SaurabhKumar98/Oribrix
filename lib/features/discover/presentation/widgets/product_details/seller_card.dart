// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

// class SellerCard extends StatelessWidget {
//   const SellerCard({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
//       builder: (context, state) {
//         // final seller = state.product!.seller;

//         return Container(
//           padding: EdgeInsets.all(context.wp(4)),
//           decoration: BoxDecoration(
//             color: context.appTheme.white,
//             borderRadius: BorderRadius.circular(context.radius(26)),
//             boxShadow: [
//               BoxShadow(
//                 color: context.appTheme.primary.withValues(alpha: 0.25),
//                 offset: Offset(0, 4),
//                 blurRadius: 10,
//               ),
//             ],
//           ),
//           child: Row(
//             children: [
//               Container(
//                 width: context.wp(14),
//                 height: context.wp(14),
//                 decoration: BoxDecoration(
//                   color: context.appTheme.black,
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(Icons.storefront, color: context.appTheme.white),
//               ),

//               SizedBox(width: context.wp(3)),

//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'SOLD BY',
//                       style: TextStyle(
//                         fontSize: context.sp(11),
//                         fontWeight: FontWeight.w700,
//                         color: context.appTheme.textSecondary,
//                       ),
//                     ),

//                     SizedBox(height: context.hp(.3)),

//                     // Text(
//                     //   seller.name,
//                     //   style: TextStyle(
//                     //     fontSize: context.sp(20),
//                     //     fontWeight: FontWeight.w800,
//                     //   ),
//                     // ),

//                     SizedBox(height: context.hp(.5)),

//                     Row(
//                       children: [
//                         // Icon(
//                         //   seller.isKycVerified
//                         //       ? Icons.verified
//                         //       : Icons.error_outline,
//                         //   color: seller.isKycVerified
//                         //       ? Colors.green
//                         //       : Colors.orange,
//                         //   size: context.sp(16),
//                         // ),

//                         SizedBox(width: context.wp(1.5)),

//                         // Text(
//                         //   seller.isKycVerified
//                         //       ? 'KYC Verified'
//                         //       : 'KYC Pending',
//                         //   style: TextStyle(
//                         //     fontSize: context.sp(13),
//                         //     fontWeight: FontWeight.w600,
//                         //     color: seller.isKycVerified
//                         //         ? Colors.green
//                         //         : Colors.orange,
//                         //   ),
//                         // ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               Icon(
//                 Icons.chevron_right,
//                 color: Colors.grey.shade500,
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }