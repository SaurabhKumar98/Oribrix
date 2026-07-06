import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/discover/domain/repository/discover_products/discover_products_repository.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_bloc.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_event.dart';
import 'package:housizy/features/discover/presentation/bloc/discover_products/discover_products_state.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_banner_card.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_filter_chip.dart';
import 'package:housizy/features/discover/presentation/widgets/discover_products/discover_product_card.dart';

class DiscoverProductsScreen extends StatelessWidget {
  final String category;
  final String image;

  const DiscoverProductsScreen({
    super.key,
    required this.category,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          DiscoverProductsBloc(sl<DiscoverProductsRepository>())
            ..add(DiscoverProductsLoaded(category)),

      child: _DiscoverProductsView(category: category, image: image),
    );
  }
}

class _DiscoverProductsView extends StatelessWidget {
  final String category;
  final String image;

  const _DiscoverProductsView({required this.category, required this.image});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscoverProductsBloc, DiscoverProductsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8F8F8),

          appBar: AppAppBar(title: category),

          body: state.loading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(context.wp(4)),
                  child: Column(
                    children: [
                      discoverBannerCard(
                        context,
                        title: category,
                        image: image,
                      ),
                      SizedBox(height: context.hp(2)),
                      Row(
                        children: [
                          discoverFilterChip(
                            context,
                            title: 'All',
                            selected: true,
                          ),

                          SizedBox(width: context.wp(2)),

                          discoverFilterChip(
                            context,
                            title: 'Express',
                            selected: false,
                          ),
                        ],
                      ),

                      SizedBox(height: context.hp(2)),

                      ...state.products.map(
                        (e) => Padding(
                          padding: EdgeInsets.only(bottom: context.hp(2)),
                          child: discoverProductCard(context, e),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
