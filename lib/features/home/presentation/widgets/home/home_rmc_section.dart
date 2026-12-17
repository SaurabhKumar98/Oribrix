import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_event.dart';
import 'package:housizy/features/home/presentation/bloc/home/home_state.dart';
import 'package:housizy/features/home/presentation/widgets/home/home_title_subtitle.dart';
import 'package:housizy/features/rmc/domain/rmc_rules.dart';
import 'package:housizy/features/rmc/presentation/widgets/rmc_listing_tile.dart';

class HomeRmcSection extends StatelessWidget {
  const HomeRmcSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      buildWhen: (previous, current) =>
          previous.data?.rmcListings != current.data?.rmcListings ||
          previous.isRmcLoadingMore != current.isRmcLoadingMore,
      builder: (context, state) {
        final page = state.data?.rmcListings;
        final listings = page?.listings ?? const [];
        if (listings.isEmpty) {
          return const SizedBox.shrink();
        }

        final hasMore = page != null &&
            rmcHasMore(pagination: page.pagination, itemCount: listings.length);

        return Padding(
          padding: EdgeInsets.fromLTRB(
            context.wp(3.5),
            0,
            context.wp(3.5),
            context.hp(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              homeSectionTitlewithSubtitle(
                context,
                'Ready-mix concrete',
                'Request a quote from a provider',
                trailing: TextButton(
                  onPressed: () => context.push(AppRoutes.rmcListings),
                  child: const Text('See all'),
                ),
              ),
              SizedBox(height: context.hp(1.2)),
              for (var i = 0; i < listings.length; i++) ...[
                if (i > 0) SizedBox(height: context.hp(1)),
                RmcListingTile(listing: listings[i]),
              ],
              if (hasMore || state.isRmcLoadingMore) ...[
                SizedBox(height: context.hp(0.6)),
                Align(
                  alignment: Alignment.center,
                  child: state.isRmcLoadingMore
                      ? Padding(
                          padding: EdgeInsets.symmetric(vertical: context.hp(1)),
                          child: SizedBox(
                            width: context.wp(5),
                            height: context.wp(5),
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: context.appTheme.primary,
                            ),
                          ),
                        )
                      : TextButton(
                          onPressed: () {
                            context.read<HomeBloc>().add(const HomeRmcLoadMore());
                          },
                          child: const Text('Load more'),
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
