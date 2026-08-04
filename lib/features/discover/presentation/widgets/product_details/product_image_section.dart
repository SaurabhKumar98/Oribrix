import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_event.dart';
import 'package:housizy/features/discover/presentation/bloc/product_details/product_details_state.dart';

class ProductImageSection extends StatelessWidget {
  const ProductImageSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final product = state.product?.product;

        final List<String> images = [
          if ((product?.thumbnail ?? "").isNotEmpty) product!.thumbnail,
          ...?product?.images.where((e) => e != product.thumbnail),
        ];

        if (images.isEmpty) {
          return const SizedBox.shrink();
        }

        final selectedIndex = state.selectedImage >= images.length
            ? 0
            : state.selectedImage;

        return Container(
          padding: EdgeInsets.all(context.wp(4)),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                context.appTheme.primary.withValues(alpha: .06),
                context.appTheme.white,
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(context.radius(24)),
          ),
          child: Column(
            children: [
              Stack(
                children: [
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierColor: Colors.black54,
                        builder: (_) {
                          final pageController = PageController(
                            initialPage: selectedIndex,
                          );
                          final currentIndex = ValueNotifier<int>(
                            selectedIndex,
                          );

                          return Dialog.fullscreen(
                            backgroundColor: Colors.white,
                            child: SafeArea(
                              child: Stack(
                                children: [
                                  Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              onPressed: () =>
                                                  Navigator.pop(context),
                                              icon: Container(
                                                decoration: BoxDecoration(
                                                  color: context.appTheme.error,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color:
                                                        context.appTheme.border,
                                                  ),
                                                ),
                                                child: Icon(
                                                  Icons.close,
                                                  color: context.appTheme.white,
                                                ),
                                              ),
                                            ),
                                            // const Spacer(),
                                            // ValueListenableBuilder<int>(
                                            //   valueListenable: currentIndex,
                                            //   builder: (_, value, __) {
                                            //     return Text(
                                            //       "${value + 1}/${images.length}",
                                            //       style: const TextStyle(
                                            //         fontSize: 16,
                                            //         fontWeight: FontWeight.w600,
                                            //       ),
                                            //     );
                                            //   },
                                            // ),
                                          ],
                                        ),
                                      ),

                                      Expanded(
                                        child: PageView.builder(
                                          controller: pageController,
                                          itemCount: images.length,
                                          onPageChanged: (index) {
                                            currentIndex.value = index;
                                          },
                                          itemBuilder: (_, index) {
                                            return InteractiveViewer(
                                              child: Center(
                                                child: Hero(
                                                  tag: images[index],
                                                  child: AppCachedImage(
                                                    imageUrl: images[index],
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),

                                      ValueListenableBuilder<int>(
                                        valueListenable: currentIndex,
                                        builder: (_, value, __) {
                                          return Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 24,
                                              top: 12,
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: List.generate(
                                                images.length,
                                                (index) {
                                                  final selected =
                                                      value == index;

                                                  return AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 250,
                                                    ),
                                                    margin:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 4,
                                                        ),
                                                    width: selected ? 24 : 8,
                                                    height: 8,
                                                    decoration: BoxDecoration(
                                                      color: selected
                                                          ? context
                                                                .appTheme
                                                                .primary
                                                          : context
                                                                .appTheme
                                                                .textSecondary,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: Hero(
                      tag: images[selectedIndex],
                      child: Container(
                        height: context.hp(32),
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: context.appTheme.white,
                          borderRadius: BorderRadius.circular(
                            context.radius(22),
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            context.radius(22),
                          ),
                          child: InteractiveViewer(
                            minScale: 1,
                            maxScale: 4,
                            boundaryMargin: const EdgeInsets.all(20),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 350),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween(
                                      begin: .95,
                                      end: 1.0,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: AppCachedImage(
                                key: ValueKey(images[selectedIndex]),
                                imageUrl: images[selectedIndex],
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Positioned(
                  //   top: 12,
                  //   right: 12,
                  //   child: Container(
                  //     padding: EdgeInsets.symmetric(
                  //       horizontal: context.wp(3),
                  //       vertical: context.hp(.5),
                  //     ),
                  //     decoration: BoxDecoration(
                  //       color: Colors.black54,
                  //       borderRadius: BorderRadius.circular(20),
                  //     ),
                  //     child: Text(
                  //       "${selectedIndex + 1}/${images.length}",
                  //       style: TextStyle(
                  //         color: Colors.white,
                  //         fontSize: context.sp(11),
                  //         fontWeight: FontWeight.w600,
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ],
              ),

              if (images.length > 1) ...[
                SizedBox(height: context.hp(2)),

                SizedBox(
                  height: context.wp(20),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: images.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(width: context.wp(2.5)),
                    itemBuilder: (_, index) {
                      final selected = index == selectedIndex;

                      return InkWell(
                        borderRadius: BorderRadius.circular(context.radius(16)),
                        onTap: () {
                          context.read<ProductDetailsBloc>().add(
                            ProductImageChanged(index: index),
                          );
                        },
                        child: AnimatedScale(
                          scale: selected ? 1.08 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: EdgeInsets.all(
                              selected ? context.wp(.8) : context.wp(.5),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                context.radius(16),
                              ),
                              border: Border.all(
                                color: selected
                                    ? context.appTheme.primary
                                    : Colors.grey.shade300,
                                width: selected ? 2 : 1,
                              ),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                        color: context.appTheme.primary
                                            .withValues(alpha: .25),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(
                                context.radius(12),
                              ),
                              child: SizedBox(
                                width: context.wp(17),
                                height: context.wp(17),
                                child: AppCachedImage(
                                  imageUrl: images[index],
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
