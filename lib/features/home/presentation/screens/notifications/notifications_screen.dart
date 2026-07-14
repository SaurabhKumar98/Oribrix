import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:housizy/core/di/service_locator.dart';
import 'package:housizy/core/extensions/build_context_extension.dart';
import 'package:housizy/core/theme/theme_extension.dart';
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

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsBloc, NotificationsState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor:context.appTheme.background,

          appBar: AppAppBar(title: "Notifications"),

          body: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.wp(4),
                vertical: context.hp(2),
              ),

              child: ListView.builder(
                physics: const BouncingScrollPhysics(),

                itemCount: state.notifications.length,

                itemBuilder: (context, index) {
                  return notificationTile(context, state.notifications[index]);
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
