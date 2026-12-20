import 'package:awesome_notifications/awesome_notifications_method_channel.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/core/notifications/notification_helper.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';
import 'package:flutter_todo_app/features/task_management/presentation/screens/notifications_screen.dart';

class _FakeNotificationRepository extends Fake
    implements TaskNotificationRepository {
  final List<(String userId, String notificationId)> deletedNotifications = [];
  final List<String> deletedAllForUsers = [];

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    deletedNotifications.add((userId, notificationId));
  }

  @override
  Future<void> deleteAllNotifications({required String userId}) async {
    deletedAllForUsers.add(userId);
  }
}

class _FakeFirestoreRepository extends Fake implements TaskRepository {
  final List<(String? userId, String taskId, bool isCompleted)>
      completionUpdates = [];

  @override
  Future<void> updateTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    completionUpdates.add((userId, taskId, isCompleted));
  }
}

void main() {
  const awesomeChannel = MethodChannel('awesome_notifications');
  const iosBadgeChannel = MethodChannel('com.flutter_todo_app/badge');

  late List<MethodCall> awesomeCalls;
  late List<MethodCall> iosBadgeCalls;
  late _FakeNotificationRepository fakeNotificationRepo;
  late _FakeFirestoreRepository fakeFirestoreRepo;

  setUp(() {
    awesomeCalls = [];
    iosBadgeCalls = [];
    fakeNotificationRepo = _FakeNotificationRepository();
    fakeFirestoreRepo = _FakeFirestoreRepository();
    NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
    AwesomeNotificationsPlatform.instance = MethodChannelAwesomeNotifications();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(awesomeChannel, (call) async {
      awesomeCalls.add(call);
      if (call.method == 'getBadgeCount') return 0;
      return null;
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(iosBadgeChannel, (call) async {
      iosBadgeCalls.add(call);
      if (call.method == 'syncBadgeWithDeliveredNotifications') return 0;
      return null;
    });
  });

  tearDown(() {
    NotificationHelper.debugPlatformOverride = null;
    AwesomeNotificationsPlatform.resetInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(awesomeChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(iosBadgeChannel, null);
  });

  Widget buildTestApp({
    required List<TaskNotification> notifications,
    required List<Task> tasks,
  }) {
    return ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(
          const AuthUser(uid: 'test-user'),
        ),
        loadNotificationsProvider('test-user').overrideWith(
          (ref) => Stream.value(notifications),
        ),
        loadTasksProvider('test-user').overrideWith(
          (ref) => Stream.value(tasks),
        ),
        taskNotificationRepositoryProvider.overrideWithValue(fakeNotificationRepo),
        taskRepositoryProvider.overrideWithValue(fakeFirestoreRepo),
      ],
      child: const MaterialApp(home: NotificationsScreen()),
    );
  }

  testWidgets('opening screen clears iOS delivered notifications and badge', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(notifications: const [], tasks: const []));
    await tester.pumpAndSettle();

    expect(
      awesomeCalls.map((c) => c.method),
      containsAll(['dismissAllNotifications', 'resetBadge']),
    );
    expect(
      iosBadgeCalls.map((c) => c.method),
      contains('clearAllDeliveredAndResetBadge'),
    );
  });

  testWidgets('groups past and upcoming notifications and handles orphan task', (
    tester,
  ) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'n-past',
        taskId: 't1',
        notificationTime: now.subtract(const Duration(hours: 2)),
      ),
      TaskNotification(
        id: 'n-upcoming',
        taskId: 't2',
        notificationTime: now.add(const Duration(hours: 3)),
      ),
      TaskNotification(
        id: 'n-orphan',
        taskId: 'missing-task',
        notificationTime: now.subtract(const Duration(minutes: 30)),
      ),
    ];
    final tasks = [
      Task(
        id: 't1',
        title: 'Past Task',
        description: 'Review PR',
        date: now,
        priority: 'High',
        isCompleted: true,
      ),
      Task(
        id: 't2',
        title: 'Upcoming Task',
        description: '',
        date: now,
        priority: 'Low',
      ),
    ];

    await tester.pumpWidget(buildTestApp(notifications: notifications, tasks: tasks));
    await tester.pumpAndSettle();

    expect(find.text('Past (2)'), findsOneWidget);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Past Task'), findsOneWidget);
    expect(find.text('Upcoming Task'), findsOneWidget);
    expect(find.text('Task not found'), findsOneWidget);

    final pastTitle = tester.widget<Text>(find.text('Past Task'));
    expect(pastTitle.style?.decoration, TextDecoration.lineThrough);
  });

  testWidgets('individual delete button removes notification and cancels local alert', (
    tester,
  ) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'n1',
        taskId: 'task-1',
        notificationTime: now.subtract(const Duration(minutes: 10)),
      ),
    ];
    final tasks = [
      Task(
        id: 'task-1',
        title: 'Single Delete Task',
        description: '',
        date: now,
        priority: 'Medium',
      ),
    ];

    await tester.pumpWidget(buildTestApp(notifications: notifications, tasks: tasks));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete notification'));
    await tester.pumpAndSettle();

    expect(fakeNotificationRepo.deletedNotifications, [('test-user', 'n1')]);
    final cancelCall = awesomeCalls.firstWhere(
      (c) => c.method == 'cancelNotification',
    );
    expect(cancelCall.arguments, 'task-1'.hashCode);
    expect(find.text('Notification deleted'), findsOneWidget);
  });

  testWidgets('swipe dismisses notification and deletes it', (tester) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'n-swipe',
        taskId: 'task-swipe',
        notificationTime: now.add(const Duration(hours: 1)),
      ),
    ];

    await tester.pumpWidget(buildTestApp(notifications: notifications, tasks: const []));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(fakeNotificationRepo.deletedNotifications, [('test-user', 'n-swipe')]);
  });

  testWidgets('tapping item opens detail dialog and supports completion toggle', (
    tester,
  ) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'n1',
        taskId: 'task-1',
        notificationTime: now.add(const Duration(hours: 1)),
      ),
    ];
    final tasks = [
      Task(
        id: 'task-1',
        title: 'Detail Task',
        description: 'Check details',
        date: now,
        priority: 'High',
        isCompleted: false,
      ),
    ];

    await tester.pumpWidget(buildTestApp(notifications: notifications, tasks: tasks));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Detail Task'));
    await tester.pumpAndSettle();

    expect(find.text('Check details'), findsOneWidget);
    expect(find.text('Priority: High'), findsOneWidget);
    expect(find.text('Mark Complete'), findsOneWidget);

    await tester.tap(find.text('Mark Complete'));
    await tester.pumpAndSettle();

    expect(
      fakeFirestoreRepo.completionUpdates,
      [('test-user', 'task-1', true)],
    );
    expect(
      awesomeCalls.where((c) => c.method == 'cancelNotification').length,
      1,
    );
  });

  testWidgets('Delete All confirms before deleting all notifications and resetting badge', (
    tester,
  ) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'n1',
        taskId: 't1',
        notificationTime: now.subtract(const Duration(hours: 1)),
      ),
      TaskNotification(
        id: 'n2',
        taskId: 't2',
        notificationTime: now.add(const Duration(hours: 1)),
      ),
    ];

    await tester.pumpWidget(buildTestApp(notifications: notifications, tasks: const []));
    await tester.pumpAndSettle();

    // Open confirm dialog and cancel first
    await tester.tap(find.byTooltip('Delete All Notifications'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Delete all 2 notifications?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(fakeNotificationRepo.deletedAllForUsers, isEmpty);

    // Clear recorded init calls and confirm deletion
    awesomeCalls.clear();
    iosBadgeCalls.clear();

    await tester.tap(find.byTooltip('Delete All Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete All'));
    await tester.pumpAndSettle();

    expect(fakeNotificationRepo.deletedAllForUsers, ['test-user']);
    expect(
      awesomeCalls.map((c) => c.method),
      containsAll([
        'cancelAllNotifications',
        'dismissAllNotifications',
        'resetBadge',
      ]),
    );
    expect(
      iosBadgeCalls.map((c) => c.method),
      contains('clearAllDeliveredAndResetBadge'),
    );
    expect(find.text('Deleted all 2 notifications'), findsOneWidget);
  });

  testWidgets('shows empty state and snackbar when Delete All tapped with 0 items', (
    tester,
  ) async {
    await tester.pumpWidget(buildTestApp(notifications: const [], tasks: const []));
    await tester.pumpAndSettle();

    expect(find.text('No notifications'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete All Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications to delete'), findsOneWidget);
  });
}
