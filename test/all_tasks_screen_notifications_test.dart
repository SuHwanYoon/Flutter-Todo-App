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
import 'package:flutter_todo_app/features/task_management/presentation/screens/all_tasks_screen.dart';
import 'package:flutter_todo_app/features/task_management/presentation/screens/notifications_screen.dart';

class _FakeNotificationRepository extends Fake
    implements TaskNotificationRepository {
  final List<(String userId, List<String> taskIds)> batchDeletedTaskIds = [];

  @override
  Stream<List<TaskNotification>> watchNotificationsForTask({
    required String userId,
    required String taskId,
  }) {
    return Stream.value(const []);
  }

  @override
  Future<void> batchDeleteNotificationsForTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    batchDeletedTaskIds.add((userId, taskIds));
  }
}

class _FakeFirestoreRepository extends Fake implements TaskRepository {
  final List<(String userId, List<String> taskIds)> batchDeletedTaskIds = [];

  @override
  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    batchDeletedTaskIds.add((userId, taskIds));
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

  Widget buildApp({
    required List<Task> tasks,
    required List<TaskNotification> notifications,
  }) {
    return ProviderScope(
      overrides: [
        currentUserProvider.overrideWithValue(
          const AuthUser(uid: 'test-user'),
        ),
        loadTasksProvider('test-user').overrideWith(
          (ref) => Stream.value(tasks),
        ),
        loadNotificationsProvider('test-user').overrideWith(
          (ref) => Stream.value(notifications),
        ),
        taskNotificationRepositoryProvider.overrideWithValue(fakeNotificationRepo),
        taskRepositoryProvider.overrideWithValue(fakeFirestoreRepo),
      ],
      child: const MaterialApp(home: AllTasksScreen()),
    );
  }

  testWidgets('bell badge counts only past notifications and navigates on tap', (
    tester,
  ) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'p1',
        taskId: 't1',
        notificationTime: now.subtract(const Duration(minutes: 10)),
      ),
      TaskNotification(
        id: 'p2',
        taskId: 't2',
        notificationTime: now.subtract(const Duration(hours: 1)),
      ),
      TaskNotification(
        id: 'u1',
        taskId: 't3',
        notificationTime: now.add(const Duration(hours: 2)),
      ),
    ];

    await tester.pumpWidget(buildApp(tasks: const [], notifications: notifications));
    await tester.pumpAndSettle();

    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.isLabelVisible, isTrue);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
  });

  testWidgets('bell badge label is hidden when only upcoming notifications exist', (
    tester,
  ) async {
    final now = DateTime.now();
    final notifications = [
      TaskNotification(
        id: 'u1',
        taskId: 't1',
        notificationTime: now.add(const Duration(hours: 2)),
      ),
    ];

    await tester.pumpWidget(buildApp(tasks: const [], notifications: notifications));
    await tester.pumpAndSettle();

    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.isLabelVisible, isFalse);
  });

  testWidgets('Delete All tasks also cancels local notifications and resets badge', (
    tester,
  ) async {
    final now = DateTime.now();
    final tasks = [
      Task(
        id: 't1',
        title: 'Task One',
        description: '',
        date: now,
        priority: 'High',
      ),
    ];

    await tester.pumpWidget(buildApp(tasks: tasks, notifications: const []));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Manage all tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete All'));
    await tester.pumpAndSettle();

    expect(find.text('Delete all 1 tasks?\nThis action cannot be undone.'),
        findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(fakeNotificationRepo.batchDeletedTaskIds.length, 1);
    expect(fakeNotificationRepo.batchDeletedTaskIds.first.$1, 'test-user');
    expect(fakeNotificationRepo.batchDeletedTaskIds.first.$2, ['t1']);
    expect(fakeFirestoreRepo.batchDeletedTaskIds.length, 1);
    expect(fakeFirestoreRepo.batchDeletedTaskIds.first.$1, 'test-user');
    expect(fakeFirestoreRepo.batchDeletedTaskIds.first.$2, ['t1']);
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
  });
}
