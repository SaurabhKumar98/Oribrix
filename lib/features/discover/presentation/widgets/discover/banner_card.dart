// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/router/app_routes.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/core/utils/app_cached_image.dart';
// import 'package:housizy/features/discover/presentation/bloc/discover/discover_state.dart';

// Widget bannerCard(BuildContext context, DiscoverState state) {
//   return InkWell(
//     borderRadius: BorderRadius.circular(context.radius(28)),
//     onTap: () {
//       context.push(
//         AppRoutes.discoverProducts,
//         extra: {
//           'categoryId': state.selectedCategory?.id,
//           'title': state.selectedCategory?.name ?? '',
//           'image': state.selectedCategory?.image ?? '',
//         },
//       );
//     },
//     child: SizedBox(
//       height: context.hp(18),
//       width: double.infinity,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(context.radius(28)),
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             AppCachedImage(
//               imageUrl: state.selectedCategory?.image ?? '',
//               fit: BoxFit.cover,
//             ),

//             Container(
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.bottomCenter,
//                   end: Alignment.topCenter,
//                   colors: [
//                     context.appTheme.black.withValues(alpha: 0.55),
//                     Colors.transparent,
//                   ],
//                 ),
//               ),
//             ),

//             Padding(
//               padding: EdgeInsets.all(context.wp(4)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   Text(
//                     '${state.selectedCategory?.name ?? ''}',
//                     style: TextStyle(
//                       fontSize: context.sp(20),
//                       fontWeight: FontWeight.w700,
//                       color: context.appTheme.white,
//                     ),
//                   ),

//                   SizedBox(height: context.hp(0.5)),

//                   Text(
//                     'Compare brands, vendors & prices',
//                     style: TextStyle(
//                       fontSize: context.sp(13),
//                       fontWeight: FontWeight.w500,
//                       color: context.appTheme.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }
