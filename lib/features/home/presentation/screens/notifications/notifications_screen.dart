import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/constants/app_lottie_assets.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
import 'package:housizy/core/utils/app_lottie.dart';
import 'package:housizy/core/widget/app_appbar.dart';
import 'package:housizy/features/home/domain/repository/notifications/notifications_repository.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_bloc.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_event.dart';
import 'package:housizy/features/home/presentation/bloc/notifications/notifications_state.dart';
import 'package:housizy/features/home/presentation/widgets/notifications/notification_tile.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          NotificationsBloc(sl<NotificationsRepository>())
            ..add(const NotificationsLoaded()),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatefulWidget {
  const _NotificationsView();

  @override
  State<_NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<_NotificationsView> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      final bloc = context.read<NotificationsBloc>();

      final state = bloc.state;

      if (!state.isLoading && !state.isPaginationLoading && state.hasMore) {
        bloc.add(const NotificationsLoadMore());
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.appTheme.background,

          appBar: const AppAppBar(title: 'Notifications'),

          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.wp(2),
                    vertical: context.hp(1),
                  ),
                  child: state.notifications.isEmpty
                      ? _emptyNotifications(context)
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: context.wp(2),
                          ),
                          controller: _scrollController,
                          itemCount:
                              state.notifications.length +
                              (state.isPaginationLoading ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= state.notifications.length) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                  vertical: context.hp(2),
                                ),
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            return notificationTile(
                              context,
                              state.notifications[index],
                            );
                          },
                        ),
                ),
        );
      },
    );
  }

  Widget _emptyNotifications(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.wp(4)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppLottie(asset: AppLottieAssets.notificationsEmpty),

          SizedBox(height: context.hp(2)),

          Text(
            'No Notifications',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: context.sp(20),
              fontWeight: FontWeight.bold,
              color: context.appTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
