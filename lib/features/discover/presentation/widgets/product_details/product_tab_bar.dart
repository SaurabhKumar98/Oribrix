// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

// class ProductTabBar extends StatelessWidget {
//   const ProductTabBar({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
//       builder: (context, state) {
//         final product = state.product;

//         final tabs = [
//           (
//             title: "Specs",
//             icon: Icons.inventory_2_outlined,
//             count: product?.product.attributes.length ?? 0,
//           ),
//           // (
//           //   title: "Delivery",
//           //   icon: Icons.local_shipping_outlined,
//           //   count: product?.inventory.length ?? 0,
//           // ),
//           // (
//           //   title: "Reviews",
//           //   icon: Icons.star_outline_rounded,
//           //   count: product?.reviews.length ?? 0,
//           // ),
//         ];

//         return Container(
//           padding: EdgeInsets.all(context.wp(1)),
//           decoration: BoxDecoration(
//             color: context.appTheme.white,
//             borderRadius: BorderRadius.circular(context.radius(30)),
//             border: Border.all(
//               color: context.appTheme.border.withValues(alpha: .5),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: .05),
//                 blurRadius: 12,
//                 offset: const Offset(0, 5),
//               ),
//             ],
//           ),
//           child: Row(
//             children: List.generate(tabs.length, (index) {
//               final tab = tabs[index];
//               final selected = state.selectedTab == index;

//               return Expanded(
//                 child: InkWell(
//                   borderRadius: BorderRadius.circular(context.radius(24)),
//                   onTap: () {
//                     context.read<ProductDetailsBloc>().add(
//                       ProductTabChanged(index: index),
//                     );
//                   },
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 250),
//                     curve: Curves.easeInOut,
//                     padding: EdgeInsets.symmetric(vertical: context.hp(1.1)),
//                     decoration: BoxDecoration(
//                       color: selected
//                           ? context.appTheme.primary
//                           : Colors.transparent,
//                       borderRadius: BorderRadius.circular(context.radius(24)),
//                     ),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           tab.icon,
//                           size: context.sp(18),
//                           color: selected
//                               ? Colors.white
//                               : context.appTheme.textSecondary,
//                         ),

//                         SizedBox(height: context.hp(.3)),

//                         Text(
//                           tab.title,
//                           style: TextStyle(
//                             fontSize: context.sp(12),
//                             fontWeight: FontWeight.w700,
//                             color: selected
//                                 ? Colors.white
//                                 : context.appTheme.textPrimary,
//                           ),
//                         ),

//                         SizedBox(height: context.hp(.15)),

//                         Container(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: context.wp(1.6),
//                             vertical: context.hp(.15),
//                           ),
//                           decoration: BoxDecoration(
//                             color: selected
//                                 ? Colors.white.withValues(alpha: .18)
//                                 : Colors.grey.shade100,
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Text(
//                             "${tab.count}",
//                             style: TextStyle(
//                               fontSize: context.sp(10),
//                               fontWeight: FontWeight.bold,
//                               color: selected
//                                   ? Colors.white
//                                   : context.appTheme.primary,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             }),
//           ),
//         );
//       },
//     );
//   }
// }
