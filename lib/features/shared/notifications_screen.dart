import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/theme/app_colors.dart';
import '../../config/theme/app_text_styles.dart';
import '../../core/widgets/loading_widget.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/app_providers.dart';
import '../../providers/auth_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const LoadingWidget();

    final notificationsStream =
        ref.watch(notificationRepositoryProvider).getUserNotifications(user.uid);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Notifications', style: AppTextStyles.titleMedium),
        actions: [
          TextButton(
            onPressed: () async {
              await ref
                  .read(notificationRepositoryProvider)
                  .markAllAsRead(user.uid);
            },
            child: Text('Mark all read',
                style:
                    AppTextStyles.bodySmall.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: notificationsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget();
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none,
                      size: 64, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text('No notifications',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          final notifications = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: notif.isRead
                      ? AppColors.surface
                      : AppColors.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: notif.isRead
                      ? null
                      : Border.all(
                          color: AppColors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        _notifIcon(notif.type),
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(notif.title,
                              style: AppTextStyles.titleSmall),
                          const SizedBox(height: 4),
                          Text(notif.body,
                              style: AppTextStyles.bodySmall),
                          const SizedBox(height: 4),
                          Text(
                            DateFormatter.formatRelativeTime(
                                notif.createdAt),
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    if (!notif.isRead)
                      GestureDetector(
                        onTap: () async {
                          await ref
                              .read(notificationRepositoryProvider)
                              .markAsRead(notif.notificationId);
                        },
                        child: Icon(Icons.circle,
                            size: 10, color: AppColors.primary),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _notifIcon(String type) {
    switch (type) {
      case 'booking':
        return Icons.calendar_today_rounded;
      case 'review':
        return Icons.star_rounded;
      case 'system':
        return Icons.info_outline;
      default:
        return Icons.notifications;
    }
  }
}