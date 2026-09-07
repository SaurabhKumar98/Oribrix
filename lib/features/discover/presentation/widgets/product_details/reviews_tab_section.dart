// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/core/utils/app_cached_image.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

// class ReviewsTabSection extends StatelessWidget {
//   const ReviewsTabSection({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
//       builder: (context, state) {
//         final reviews = state.product?.reviews ?? [];

//         if (reviews.isEmpty) {
//           return Container(
//             padding: EdgeInsets.all(context.wp(6)),
//             decoration: BoxDecoration(
//               color: context.appTheme.white,
//               borderRadius: BorderRadius.circular(context.radius(24)),
//             ),
//             child: Center(
//               child: Text(
//                 "No Reviews Yet",
//                 style: TextStyle(
//                   fontSize: context.sp(15),
//                   color: context.appTheme.textSecondary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           );
//         }

//         return Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Reviews",
//               style: TextStyle(
//                 fontSize: context.sp(18),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),

//             SizedBox(height: context.hp(1)),
//             Container(
//               decoration: BoxDecoration(
//                 color: context.appTheme.white,
//                 borderRadius: BorderRadius.circular(context.radius(24)),
//                 boxShadow: [
//                   BoxShadow(
//                     color: context.appTheme.primary.withValues(alpha: .15),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: ListView.separated(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: reviews.length,
//                 separatorBuilder: (_, __) =>
//                     Divider(height: 1, color: Colors.grey.shade200),
//                 itemBuilder: (context, index) {
//                   final review = reviews[index];

//                   return Padding(
//                     padding: EdgeInsets.all(context.wp(4)),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         /// Profile Image
//                         ClipOval(
//                           child: SizedBox(
//                             width: context.wp(12),
//                             height: context.wp(12),
//                             child: AppCachedImage(
//                               imageUrl: review.profileImg,
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                         ),

//                         SizedBox(width: context.wp(3)),

//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               /// Name + Rating
//                               Row(
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       review.name,
//                                       style: TextStyle(
//                                         fontSize: context.sp(15),
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),

//                                   Container(
//                                     padding: EdgeInsets.symmetric(
//                                       horizontal: context.wp(2),
//                                       vertical: context.hp(.3),
//                                     ),
//                                     decoration: BoxDecoration(
//                                       color: Colors.green,
//                                       borderRadius: BorderRadius.circular(20),
//                                     ),
//                                     child: Row(
//                                       children: [
//                                         const Icon(
//                                           Icons.star,
//                                           color: Colors.white,
//                                           size: 14,
//                                         ),
//                                         SizedBox(width: context.wp(1)),
//                                         Text(
//                                           review.rating,
//                                           style: TextStyle(
//                                             color: Colors.white,
//                                             fontSize: context.sp(11),
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),

//                               SizedBox(height: context.hp(.8)),

//                               Text(
//                                 review.comment,
//                                 style: TextStyle(
//                                   fontSize: context.sp(13),
//                                   color: context.appTheme.textSecondary,
//                                   height: 1.4,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
