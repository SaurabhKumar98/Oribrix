import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/router/app_routes.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_cached_image.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/core/widget/app_toast.dart';
import 'package:housizy/features/rmc/domain/models/rmc_listing.dart';
import 'package:housizy/features/rmc/domain/repository/rmc_repository.dart';
import 'package:housizy/features/rmc/presentation/bloc/listings/rmc_listings_bloc.dart';
import 'package:housizy/features/rmc/presentation/bloc/listings/rmc_listings_event.dart';
import 'package:housizy/features/rmc/presentation/bloc/listings/rmc_listings_state.dart';

class RmcListingsScreen extends StatelessWidget {
  const RmcListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RmcListingsBloc(sl<RmcRepository>())..add(const RmcListingsStarted()),
      child: const _RmcListingsView(),
    );
  }
}

class _RmcListingsView extends StatefulWidget {
  const _RmcListingsView();

  @override
  State<_RmcListingsView> createState() => _RmcListingsViewState();
}

class _RmcListingsViewState extends State<_RmcListingsView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels < position.maxScrollExtent - 300) return;

    final bloc = context.read<RmcListingsBloc>();
    final state = bloc.state;
    if (!state.isLoading &&
        !state.isRefreshing &&
        !state.isPaginationLoading &&
        state.hasMore) {
      bloc.add(const RmcListingsLoadMore());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final bloc = context.read<RmcListingsBloc>();
    bloc.add(const RmcListingsRefreshed());
    await bloc.stream.firstWhere(
      (state) => !state.isRefreshing && !state.isLoading,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppAppBar(
        title: 'RMC ',
        actions: [
          IconButton(
            tooltip: 'RMC requests',
            onPressed: () => context.push(AppRoutes.rmcRequests),
            icon: Icon(
              Icons.history_rounded,
              color: theme.navy,
              size: context.sp(24),
            ),
          ),
        ],
      ),
      body: BlocConsumer<RmcListingsBloc, RmcListingsState>(
        listenWhen: (previous, current) =>
            previous.errorMessage != current.errorMessage &&
            current.errorMessage.isNotEmpty &&
            current.listings.isNotEmpty,
        listener: (context, state) {
          AppToast.error(context, state.errorMessage);
        },
        builder: (context, state) {
          return Column(
            children: [
              if (state.categories.isNotEmpty) ...[
                SizedBox(height: context.hp(1.2)),
                _categoryFilters(context, state),
              ],
              Expanded(child: _body(context, state)),
            ],
          );
        },
      ),
    );
  }

  Widget _categoryFilters(BuildContext context, RmcListingsState state) {
    final categories = [
      'All',
      ...state.categories.where((item) => item != 'All'),
    ];
    return SizedBox(
      height: context.hp(4.6),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: context.wp(2)),
        itemBuilder: (context, index) {
          final label = categories[index];
          final selected = label == 'All'
              ? state.selectedCategory == null
              : state.selectedCategory == label;
          return _CategoryChip(
            label: label,
            selected: selected,
            onTap: () {
              context.read<RmcListingsBloc>().add(
                RmcCategorySelected(label == 'All' ? null : label),
              );
            },
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, RmcListingsState state) {
    if (state.isLoading && state.listings.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage.isNotEmpty && state.listings.isEmpty) {
      return Center(
        child: _MessageState(
          icon: Icons.wifi_off_rounded,
          title: 'Could not load providers',
          message: state.errorMessage,
          action: 'Try again',
          onPressed: () {
            context.read<RmcListingsBloc>().add(const RmcListingsStarted());
          },
        ),
      );
    }

    return RefreshIndicator(
      color: context.appTheme.primary,
      backgroundColor: context.appTheme.background,
      onRefresh: _refresh,
      child: state.listings.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                context.wp(6),
                context.hp(8),
                context.wp(6),
                context.hp(3),
              ),
              children: [
                _MessageState(
                  icon: Icons.foundation_outlined,
                  title: state.selectedCategory == null
                      ? 'No providers yet'
                      : 'No providers in this category',
                  message: state.selectedCategory == null
                      ? 'Ready-mix concrete providers will show up here as they are added.'
                      : 'Try another category, or pull to refresh.',
                ),
              ],
            )
          : ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                context.wp(4),
                context.hp(1.6),
                context.wp(4),
                context.hp(3),
              ),
              itemCount:
                  state.listings.length + (state.isPaginationLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.listings.length) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: context.hp(2)),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: EdgeInsets.only(bottom: context.hp(1.4)),
                  child: _ListingCard(listing: state.listings[index]),
                );
              },
            ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Material(
      color: selected ? theme.navy : theme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radius(20)),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: context.wp(3.4)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.radius(20)),
            border: Border.all(color: selected ? theme.navy : theme.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: context.sp(12.5),
              fontWeight: FontWeight.w700,
              color: selected ? theme.white : theme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final RmcListing listing;

  const _ListingCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Material(
      color: theme.white,
      borderRadius: BorderRadius.circular(context.radius(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(context.radius(20)),
        onTap: () {
          if (listing.id.isEmpty) return;
          context.push(AppRoutes.rmcQuote, extra: listing.id);
        },
        child: Ink(
          padding: EdgeInsets.all(context.wp(3.5)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(context.radius(20)),
            border: Border.all(color: theme.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Logo(url: listing.logoUrl),
              SizedBox(width: context.wp(3)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.name.isEmpty
                          ? 'Ready-mix provider'
                          : listing.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(15.5),
                        fontWeight: FontWeight.w800,
                        color: theme.textPrimary,
                      ),
                    ),
                    if (listing.category.isNotEmpty) ...[
                      SizedBox(height: context.hp(0.5)),
                      Text(
                        listing.category,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w700,
                          color: theme.primary,
                        ),
                      ),
                    ],
                    if (listing.location.isNotEmpty) ...[
                      SizedBox(height: context.hp(0.45)),
                      Text(
                        listing.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(12),
                          fontWeight: FontWeight.w500,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                    if (listing.description.isNotEmpty) ...[
                      SizedBox(height: context.hp(0.45)),
                      Text(
                        listing.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(12.5),
                          height: 1.35,
                          color: theme.textSecondary,
                        ),
                      ),
                    ],
                    SizedBox(height: context.hp(0.8)),
                    Text(
                      'Request a quote',
                      style: TextStyle(
                        fontSize: context.sp(12.5),
                        fontWeight: FontWeight.w800,
                        color: theme.navy,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.textSecondary,
                size: context.sp(22),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  final String url;

  const _Logo({required this.url});

  @override
  Widget build(BuildContext context) {
    final size = context.wp(16);
    final radius = BorderRadius.circular(context.radius(14));
    if (url.isEmpty) {
      return _logoFallback(context, size, radius);
    }
    return AppCachedImage(
      imageUrl: url,
      width: size,
      height: size,
      borderRadius: radius,
      errorWidget: _logoFallback(context, size, radius),
    );
  }

  Widget _logoFallback(BuildContext context, double size, BorderRadius radius) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.appTheme.primary.withValues(alpha: 0.08),
        borderRadius: radius,
      ),
      child: Icon(
        Icons.foundation_outlined,
        color: context.appTheme.primary,
        size: context.sp(26),
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? action;
  final VoidCallback? onPressed;

  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(8)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: context.sp(36), color: theme.navy),
          SizedBox(height: context.hp(1.2)),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w800,
              color: theme.textPrimary,
            ),
          ),
          SizedBox(height: context.hp(0.6)),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(13),
              height: 1.4,
              color: theme.textSecondary,
            ),
          ),
          if (action != null && onPressed != null) ...[
            SizedBox(height: context.hp(1.6)),
            TextButton(onPressed: onPressed, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
