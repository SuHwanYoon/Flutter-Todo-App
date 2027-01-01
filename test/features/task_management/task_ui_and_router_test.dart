import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/core/notifications/local_notification_scheduler.dart';
import 'package:flutter_todo_app/core/router/routes.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_constants.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';
import 'package:flutter_todo_app/features/authentication/domain/repositories/auth_repository.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';
import 'package:flutter_todo_app/features/task_management/presentation/screens/add_task_screen.dart';
import 'package:flutter_todo_app/features/task_management/presentation/widgets/task_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepo extends Fake implements AuthRepository {
  AuthUser? _currentUser;
  final _controller = StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() => _controller.stream;

  void dispose() => _controller.close();
}

class _FakeTaskRepo extends Fake implements TaskRepository {
  final List<(String userId, Task task)> addedTasks = [];
  final List<(String? userId, String taskId, bool isCompleted)> completions = [];
  final List<(String userId, String taskId)> deletedTasks = [];

  @override
  Future<String> addTask({required Task task, required String userId}) async {
    addedTasks.add((userId, task));
    return 'created-task-1';
  }

  @override
  Stream<List<Task>> loadTasks(String userId) => Stream.value(const []);

  @override
  Stream<List<Task>> loadCompletedTasks(String userId) =>
      Stream.value(const []);

  @override
  Stream<List<Task>> loadIncompleteTasks(String userId) =>
      Stream.value(const []);

  @override
  Future<void> updateTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    completions.add((userId, taskId, isCompleted));
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String userId,
  }) async {
    deletedTasks.add((userId, taskId));
  }
}

class _FakeNotificationRepo extends Fake
    implements TaskNotificationRepository {
  final List<(String userId, String taskId)> deletedForTask = [];

  @override
  Stream<List<TaskNotification>> watchNotificationsForTask({
    required String userId,
    required String taskId,
  }) {
    return Stream.value(const []);
  }

  @override
  Stream<List<TaskNotification>> watchAllNotifications({
    required String userId,
  }) {
    return Stream.value(const []);
  }

  @override
  Future<List<TaskNotification>> getAllNotifications({
    required String userId,
  }) async {
    return const [];
  }

  @override
  Future<void> deleteNotificationsForTask({
    required String userId,
    required String taskId,
  }) async {
    deletedForTask.add((userId, taskId));
  }
}

class _FakeScheduler extends Fake implements LocalNotificationScheduler {
  final List<int> cancelledIds = [];

  @override
  Future<void> cancelNotification(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAllNotifications() async {}

  @override
  Future<void> clearDisplayedNotificationsAndResetBadge() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Task UI Clean Architecture wiring', () {
    testWidgets('AddTaskScreen submits task through TaskController',
        (tester) async {
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeTaskRepo = _FakeTaskRepo();
      final fakeNotifRepo = _FakeNotificationRepo();
      final fakeScheduler = _FakeScheduler();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialGuestModeProvider.overrideWithValue(true),
            currentUserProvider.overrideWithValue(null),
            taskRepositoryProvider.overrideWithValue(fakeTaskRepo),
            taskNotificationRepositoryProvider.overrideWithValue(fakeNotifRepo),
            localNotificationSchedulerProvider.overrideWithValue(fakeScheduler),
          ],
          child: const MaterialApp(home: AddTaskScreen()),
        ),
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter task title'),
        'Clean Arch Task',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter task description'),
        'Verify TaskController flow',
      );

      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      final addInkWell = find.ancestor(
        of: find.text('Add Task'),
        matching: find.byType(InkWell),
      );
      await tester.ensureVisible(addInkWell);
      await tester.pumpAndSettle();
      await tester.tap(addInkWell);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error), findsNothing);
      expect(fakeTaskRepo.addedTasks.length, 1);
      expect(fakeTaskRepo.addedTasks.single.$1, guestUserId);
      expect(fakeTaskRepo.addedTasks.single.$2.title, 'Clean Arch Task');
      expect(
        fakeTaskRepo.addedTasks.single.$2.description,
        'Verify TaskController flow',
      );
    });

    testWidgets(
        'AddTaskScreen shows keyboard dismiss toolbar for both Title and Description',
        (tester) async {
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialGuestModeProvider.overrideWithValue(true),
            currentUserProvider.overrideWithValue(null),
            taskRepositoryProvider.overrideWithValue(_FakeTaskRepo()),
            taskNotificationRepositoryProvider
                .overrideWithValue(_FakeNotificationRepo()),
            localNotificationSchedulerProvider.overrideWithValue(_FakeScheduler()),
          ],
          child: const MaterialApp(home: AddTaskScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final titleField = find.widgetWithText(TextFormField, 'Enter task title');
      final descriptionField =
          find.widgetWithText(TextFormField, 'Enter task description');
      final dismissButton = find.byIcon(Icons.keyboard_hide_rounded);

      FocusNode focusNodeOf(Finder field) => tester
          .widget<TextField>(
            find.descendant(of: field, matching: find.byType(TextField)),
          )
          .focusNode!;

      // Initially no toolbar is shown.
      expect(dismissButton, findsNothing);

      // Focusing Title shows the dismiss toolbar and tapping it unfocuses Title.
      await tester.tap(titleField);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      expect(focusNodeOf(titleField).hasFocus, isTrue);
      expect(dismissButton, findsOneWidget);
      expect(find.byTooltip('Close keyboard'), findsOneWidget);

      await tester.tap(dismissButton);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(focusNodeOf(titleField).hasFocus, isFalse);
      expect(dismissButton, findsNothing);

      // Focusing Description shows the same dismiss toolbar and tapping it unfocuses Description.
      await tester.tap(descriptionField);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      expect(focusNodeOf(descriptionField).hasFocus, isTrue);
      expect(dismissButton, findsOneWidget);
      expect(find.byTooltip('Close keyboard'), findsOneWidget);

      await tester.tap(dismissButton);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(focusNodeOf(descriptionField).hasFocus, isFalse);
      expect(dismissButton, findsNothing);

      // Switching focus directly from Title to Description keeps the toolbar and dismisses Description.
      await tester.tap(titleField);
      tester.view.viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      expect(focusNodeOf(titleField).hasFocus, isTrue);
      expect(dismissButton, findsOneWidget);

      await tester.tap(descriptionField);
      await tester.pumpAndSettle();
      expect(focusNodeOf(titleField).hasFocus, isFalse);
      expect(focusNodeOf(descriptionField).hasFocus, isTrue);
      expect(dismissButton, findsOneWidget);

      await tester.tap(dismissButton);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(focusNodeOf(descriptionField).hasFocus, isFalse);
      expect(dismissButton, findsNothing);
    });

    testWidgets('TaskItem toggles completion and deletes task via TaskController',
        (tester) async {
      final fakeTaskRepo = _FakeTaskRepo();
      final fakeNotifRepo = _FakeNotificationRepo();
      final fakeScheduler = _FakeScheduler();
      final task = Task(
        id: 'task-99',
        title: 'Sample Task',
        description: 'Sample Desc',
        priority: 'High',
        date: DateTime(2026, 12, 20, 12, 0),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialGuestModeProvider.overrideWithValue(true),
            currentUserProvider.overrideWithValue(null),
            taskRepositoryProvider.overrideWithValue(fakeTaskRepo),
            taskNotificationRepositoryProvider.overrideWithValue(fakeNotifRepo),
            localNotificationSchedulerProvider.overrideWithValue(fakeScheduler),
            taskNotificationProvider(userId: guestUserId, taskId: 'task-99')
                .overrideWith((ref) => Stream.value(null)),
          ],
          child: MaterialApp(
            home: Scaffold(body: TaskItem(task)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();

      expect(fakeTaskRepo.completions, [(guestUserId, 'task-99', true)]);
      expect(fakeScheduler.cancelledIds, ['task-99'.hashCode]);

      await tester.tap(find.byIcon(Icons.delete));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(fakeNotifRepo.deletedForTask, [(guestUserId, 'task-99')]);
      expect(fakeTaskRepo.deletedTasks, [(guestUserId, 'task-99')]);
    });
  });

  group('GoRouter guest/auth redirection', () {
    testWidgets('redirects between /signIn and /main when toggling guest mode',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final fakeAuthRepo = _FakeAuthRepo();
      addTearDown(fakeAuthRepo.dispose);

      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuthRepo),
          initialGuestModeProvider.overrideWithValue(false),
          taskRepositoryProvider.overrideWithValue(_FakeTaskRepo()),
          taskNotificationRepositoryProvider
              .overrideWithValue(_FakeNotificationRepo()),
          localNotificationSchedulerProvider.overrideWithValue(_FakeScheduler()),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: Consumer(
            builder: (context, ref, _) => MaterialApp.router(
              routerConfig: ref.watch(goRouterProvider),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Continue as Guest'), findsOneWidget);

      await container.read(guestModeProvider.notifier).enterGuestMode();
      await tester.pumpAndSettle();

      expect(find.text('My Tasks'), findsOneWidget);

      await container.read(guestModeProvider.notifier).exitGuestMode();
      await tester.pumpAndSettle();

      expect(find.text('Continue as Guest'), findsOneWidget);
    });
  });
}
