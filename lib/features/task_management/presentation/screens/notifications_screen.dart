import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/common_wigets/async_value_widget.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/task_management/data/firestore_repository.dart';
import 'package:flutter_todo_app/features/task_management/data/notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/task_notification.dart';
import 'package:flutter_todo_app/utils/notification_helper.dart';
import 'package:flutter_todo_app/utils/priority_colors.dart';
import 'package:intl/intl.dart';

/// Displays past and upcoming task notifications with individual and bulk delete.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  static final DateFormat _dateTimeFormatter = DateFormat('yyyy-MM-dd HH:mm');

  @override
  void initState() {
    super.initState();
    // 알림 목록을 확인하면 OS 알림센터의 기존 알림과 앱 아이콘 배지를 0으로 초기화합니다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationHelper.clearDisplayedNotificationsAndResetBadge();
    });
  }

  Future<void> _deleteSingleNotification({
    required String userId,
    required TaskNotification notification,
  }) async {
    await ref.read(notificationRepositoryProvider).deleteNotification(
          userId: userId,
          notificationId: notification.id,
        );
    await NotificationHelper.cancelNotification(notification.taskId.hashCode);

    if (mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('Notification deleted')),
        );
    }
  }

  Future<void> _confirmDeleteAll({
    required String userId,
    required List<TaskNotification> notifications,
  }) async {
    if (notifications.isEmpty) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('No notifications to delete')),
        );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete All Notifications'),
        content: Text(
          'Delete all ${notifications.length} notifications?\n'
          'This will also cancel upcoming scheduled alerts and clear the app badge.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref
        .read(notificationRepositoryProvider)
        .deleteAllNotifications(userId: userId);
    await NotificationHelper.cancelAllNotifications();

    if (mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('Deleted all ${notifications.length} notifications'),
          ),
        );
    }
  }

  void _showNotificationDetailDialog({
    required String userId,
    required TaskNotification notification,
    required Task? task,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(task?.title ?? 'Task Not Found'),
        icon: Icon(
          task != null ? Icons.task_alt : Icons.warning_amber_rounded,
          color: task != null ? PriorityColors.getColor(task.priority) : Colors.grey,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task != null) ...[
              if (task.description.isNotEmpty) ...[
                Text(task.description),
                const SizedBox(height: 12),
              ],
              Text('Priority: ${task.priority}'),
              const SizedBox(height: 4),
              Text('Status: ${task.isCompleted ? 'Completed' : 'Incomplete'}'),
              const SizedBox(height: 4),
            ] else ...[
              const Text(
                'The task associated with this notification was deleted.',
              ),
              const SizedBox(height: 8),
            ],
            Text(
              'Alert Time: ${_dateTimeFormatter.format(notification.notificationTime)}',
            ),
          ],
        ),
        actions: [
          if (task != null)
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final nextCompleted = !task.isCompleted;
                await ref
                    .read(firestoreRepositoryProvider)
                    .updateTaskCompletion(
                      userId: userId,
                      taskId: task.id,
                      isCompleted: nextCompleted,
                    );
                if (nextCompleted) {
                  await NotificationHelper.cancelNotification(task.id.hashCode);
                }
                navigator.pop();
              },
              child: Text(
                task.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
              ),
            ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(dialogContext);
              navigator.pop();
              await _deleteSingleNotification(
                userId: userId,
                notification: notification,
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(activeUserIdProvider);

    if (userId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: Text('Please sign in to view notifications')),
      );
    }

    final notificationsAsync = ref.watch(loadNotificationsProvider(userId));
    final tasksAsync = ref.watch(loadTasksProvider(userId));
    final tasksById = <String, Task>{
      for (final task in tasksAsync.value ?? const <Task>[]) task.id: task,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Delete All Notifications',
            onPressed: () => _confirmDeleteAll(
              userId: userId,
              notifications:
                  notificationsAsync.value ?? const <TaskNotification>[],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncValueWidget<List<TaskNotification>>(
          value: notificationsAsync,
          data: (notifications) {
            if (notifications.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notifications_none,
                      size: 56,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No notifications',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            final now = DateTime.now();
            final pastNotifications = notifications
                .where((n) => !n.notificationTime.isAfter(now))
                .toList()
              ..sort(
                (a, b) => b.notificationTime.compareTo(a.notificationTime),
              );
            final upcomingNotifications = notifications
                .where((n) => n.notificationTime.isAfter(now))
                .toList()
              ..sort(
                (a, b) => a.notificationTime.compareTo(b.notificationTime),
              );

            return ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                if (pastNotifications.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Past (${pastNotifications.length})',
                  ),
                  ...pastNotifications.map(
                    (notification) => _NotificationTile(
                      notification: notification,
                      task: tasksById[notification.taskId],
                      isPast: true,
                      dateFormatter: _dateTimeFormatter,
                      onTap: () => _showNotificationDetailDialog(
                        userId: userId,
                        notification: notification,
                        task: tasksById[notification.taskId],
                      ),
                      onDelete: () => _deleteSingleNotification(
                        userId: userId,
                        notification: notification,
                      ),
                    ),
                  ),
                ],
                if (upcomingNotifications.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Upcoming (${upcomingNotifications.length})',
                  ),
                  ...upcomingNotifications.map(
                    (notification) => _NotificationTile(
                      notification: notification,
                      task: tasksById[notification.taskId],
                      isPast: false,
                      dateFormatter: _dateTimeFormatter,
                      onTap: () => _showNotificationDetailDialog(
                        userId: userId,
                        notification: notification,
                        task: tasksById[notification.taskId],
                      ),
                      onDelete: () => _deleteSingleNotification(
                        userId: userId,
                        notification: notification,
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.task,
    required this.isPast,
    required this.dateFormatter,
    required this.onTap,
    required this.onDelete,
  });

  final TaskNotification notification;
  final Task? task;
  final bool isPast;
  final DateFormat dateFormatter;
  final VoidCallback onTap;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCompleted = task?.isCompleted ?? false;

    return Dismissible(
      key: ValueKey(notification.id.isNotEmpty
          ? notification.id
          : '${notification.taskId}_${notification.notificationTime.millisecondsSinceEpoch}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        color: colorScheme.error,
        child: Icon(Icons.delete, color: colorScheme.onError),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              (isPast ? Colors.orange : colorScheme.primary).withValues(alpha: 0.15),
          child: Icon(
            isPast ? Icons.notifications_active : Icons.schedule,
            color: isPast ? Colors.orange : colorScheme.primary,
          ),
        ),
        title: Text(
          task?.title ?? 'Task not found',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: task == null ? colorScheme.onSurfaceVariant : null,
          ),
        ),
        subtitle: Text(
          '${dateFormatter.format(notification.notificationTime)}'
          '${task != null ? ' · ${task!.priority}' : ''}',
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete_outline, color: colorScheme.error),
          tooltip: 'Delete notification',
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }
}
