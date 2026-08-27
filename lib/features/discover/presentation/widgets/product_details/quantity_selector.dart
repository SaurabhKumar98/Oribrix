// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:housizy/core/extensions/build_context_extension.dart';
// import 'package:housizy/core/theme/theme_extension.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
// import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

// class QuantitySelector extends StatelessWidget {
//   const QuantitySelector({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
//       buildWhen: (previous, current) =>
//           previous.itemCount != current.itemCount ||
//           previous.cartLoading != current.cartLoading,
//       builder: (context, state) {
//         final quantity = state.itemCount;

//         return AnimatedContainer(
//           duration: const Duration(milliseconds: 250),
//           height: context.hp(5.3),
//           padding: EdgeInsets.symmetric(horizontal: context.wp(2)),
//           decoration: BoxDecoration(
//             color: context.appTheme.white,
//             borderRadius: BorderRadius.circular(context.radius(40)),
//             border: Border.all(
//               color: context.appTheme.primary.withValues(alpha: .15),
//             ),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: .05),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _ActionButton(
//                 icon: Icons.remove,
//                 enabled: !state.cartLoading && quantity > 1,
//                 onTap: () {
//                   context.read<ProductDetailsBloc>().add(
//                     ProductQuantityChanged(quantity: quantity - 1),
//                   );
//                 },
//               ),

//               SizedBox(width: context.wp(3)),

//               SizedBox(
//                 width: context.wp(10),
//                 child: Center(
//                   child: state.cartLoading
//                       ? SizedBox(
//                           width: context.wp(4),
//                           height: context.wp(4),
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: context.appTheme.primary,
//                           ),
//                         )
//                       : AnimatedSwitcher(
//                           duration: const Duration(milliseconds: 200),
//                           transitionBuilder: (child, animation) {
//                             return ScaleTransition(
//                               scale: animation,
//                               child: FadeTransition(
//                                 opacity: animation,
//                                 child: child,
//                               ),
//                             );
//                           },
//                           child: Text(
//                             "$quantity",
//                             key: ValueKey(quantity),
//                             style: TextStyle(
//                               fontSize: context.sp(18),
//                               fontWeight: FontWeight.bold,
//                               color: context.appTheme.textPrimary,
//                             ),
//                           ),
//                         ),
//                 ),
//               ),

//               SizedBox(width: context.wp(3)),

//               _ActionButton(
//                 icon: Icons.add,
//                 enabled: !state.cartLoading,
//                 onTap: () {
//                   context.read<ProductDetailsBloc>().add(
//                     ProductQuantityChanged(quantity: quantity + 1),
//                   );
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

// class _ActionButton extends StatelessWidget {
//   final IconData icon;
//   final bool enabled;
//   final VoidCallback onTap;

//   const _ActionButton({
//     required this.icon,
//     required this.enabled,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(100),
//         onTap: enabled ? onTap : null,
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 200),
//           width: context.wp(8),
//           height: context.wp(8),
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             color: enabled
//                 ? context.appTheme.primary.withValues(alpha: .10)
//                 : Colors.grey.shade100,
//           ),
//           child: Icon(
//             icon,
//             size: context.sp(17),
//             color: enabled
//                 ? context.appTheme.primary
//                 : context.appTheme.disabledText,
//           ),
//         ),
//       ),
//     );
//   }
// }
