import 'package:flutter/material.dart';
import 'package:housizy/features/home/domain/datasource/notifications/notifications_remote_datasource.dart';
import 'package:housizy/features/home/domain/models/notifications/notification_model.dart';

class NotificationsRemoteDatasourceImpl
    implements NotificationsRemoteDatasource {
  @override
  Future<List<NotificationModel>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 400));

    return const [
      NotificationModel(
        title: 'Order HZ-88421 out for delivery',
        subtitle: 'Ravi K. is 12 min away · Site B-12',
        time: 'Just now',
        icon: Icons.local_shipping_outlined,
        iconColor: Color(0xFF12A8F5),
        isUnread: true,
      ),

      NotificationModel(
        title: 'Delay alert · +6 min',
        subtitle: 'Heavy rain on ORR · auto rerouting',
        time: '4 min ago',
        icon: Icons.warning_amber_rounded,
        iconColor: Color(0xFFF59E0B),
        isUnread: true,
      ),

      NotificationModel(
        title: 'Price drop · UltraTech PPC',
        subtitle: '₹378/bag at Sarjapur Depot (-7%)',
        time: '1 hr',
        icon: Icons.sell_outlined,
        iconColor: Color(0xFF12A8F5),
        isUnread: true,
      ),

      NotificationModel(
        title: 'GST Invoice INV-88418 ready',
        subtitle: 'Site A-04 · ₹12,200 · download now',
        time: 'Yesterday',
        icon: Icons.receipt_long_outlined,
        iconColor: Color(0xFF1846A3),
        isUnread: false,
      ),

      NotificationModel(
        title: '₹500 referral credited',
        subtitle: 'Friend Mahesh placed first order',
        time: '2 days',
        icon: Icons.card_giftcard,
        iconColor: Color(0xFF10B981),
        isUnread: false,
      ),

      NotificationModel(
        title: 'Bulk Saver unlocked',
        subtitle: 'Gold tier · up to 18% off on BOQs > ₹1L',
        time: '3 days',
        icon: Icons.auto_awesome_outlined,
        iconColor: Color(0xFF0D7CC1),
        isUnread: false,
      ),
    ];
  }
}
