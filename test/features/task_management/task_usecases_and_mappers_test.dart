import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/core/notifications/local_notification_scheduler.dart';
import 'package:flutter_todo_app/features/task_management/application/task_usecases.dart';
import 'package:flutter_todo_app/features/task_management/data/mappers/firestore_mappers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';

class _FakeTaskRepo extends Fake implements TaskRepository {
  final List<Task> addedTasks = [];
  final List<(String userId, String taskId)> deletedTasks = [];
  final List<(String? userId, String taskId, bool isCompleted)> completions = [];
  final List<(String userId, List<String> taskIds)> batchDeletes = [];

  @override
  Future<String> addTask({required Task task, required String userId}) async {
    addedTasks.add(task);
    return 'task-123';
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String userId,
  }) async {
    deletedTasks.add((userId, taskId));
  }

  @override
  Future<void> updateTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    completions.add((userId, taskId, isCompleted));
  }

  @override
  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    batchDeletes.add((userId, taskIds));
  }
}

class _FakeNotificationRepo extends Fake
    implements TaskNotificationRepository {
  final List<TaskNotification> added = [];
  final List<TaskNotification> updated = [];
  final List<(String userId, String taskId)> deletedByTask = [];
  final List<(String userId, String notificationId)> deletedById = [];
  final List<(String userId, List<String> taskIds)> batchDeleted = [];
  final List<String> deletedAll = [];

  @override
  Future<void> addNotification({
    required String userId,
    required TaskNotification notification,
  }) async {
    added.add(notification);
  }

  @override
  Future<void> updateNotification({
    required String userId,
    required String notificationId,
    required TaskNotification notification,
  }) async {
    updated.add(notification);
  }

  @override
  Future<void> deleteNotificationsForTask({
    required String userId,
    required String taskId,
  }) async {
    deletedByTask.add((userId, taskId));
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    deletedById.add((userId, notificationId));
  }

  @override
  Future<void> batchDeleteNotificationsForTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    batchDeleted.add((userId, taskIds));
  }

  @override
  Future<void> deleteAllNotifications({required String userId}) async {
    deletedAll.add(userId);
  }
}

class _FakeScheduler extends Fake implements LocalNotificationScheduler {
  final List<(int id, String title, DateTime scheduledTime, String? payload)>
      scheduled = [];
  final List<int> cancelledIds = [];
  int cancelAllCount = 0;

  @override
  Future<void> scheduleNotification({
    required int id,
    required String title,
    String body = "Don't forget!",
    required DateTime scheduledTime,
    String? payload,
  }) async {
    scheduled.add((id, title, scheduledTime, payload));
  }

  @override
  Future<void> cancelNotification(int id) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAllNotifications() async {
    cancelAllCount++;
  }
}

void main() {
  group('TaskUseCases', () {
    late _FakeTaskRepo taskRepo;
    late _FakeNotificationRepo notificationRepo;
    late _FakeScheduler scheduler;
    late TaskUseCases useCases;

    setUp(() {
      taskRepo = _FakeTaskRepo();
      notificationRepo = _FakeNotificationRepo();
      scheduler = _FakeScheduler();
      useCases = TaskUseCases(
        taskRepository: taskRepo,
        notificationRepository: notificationRepo,
        notificationScheduler: scheduler,
      );
    });

    test('createTask saves notification and schedules alert when time is given',
        () async {
      final now = DateTime(2026, 12, 20, 10, 0);
      final reminder = DateTime(2026, 12, 20, 15, 0);
      final task = Task(
        title: 'Write tests',
        description: 'Clean architecture',
        priority: 'High',
        date: now,
      );

      final id = await useCases.createTask(
        userId: 'u1',
        task: task,
        notificationTime: reminder,
      );

      expect(id, 'task-123');
      expect(taskRepo.addedTasks.length, 1);
      expect(notificationRepo.added.single.taskId, 'task-123');
      expect(notificationRepo.added.single.notificationTime, reminder);
      expect(scheduler.scheduled.single.$1, 'task-123'.hashCode);
      expect(scheduler.scheduled.single.$2, 'Write tests');
    });

    test('createTask skips notification when notificationTime is null',
        () async {
      final task = Task(
        title: 'Plain task',
        description: '',
        priority: 'Low',
        date: DateTime(2026, 12, 20),
      );

      await useCases.createTask(userId: 'u1', task: task);

      expect(notificationRepo.added, isEmpty);
      expect(scheduler.scheduled, isEmpty);
    });

    test('deleteTask deletes task, notification records, and local schedule',
        () async {
      await useCases.deleteTask(userId: 'u1', taskId: 't1');

      expect(notificationRepo.deletedByTask, [('u1', 't1')]);
      expect(scheduler.cancelledIds, ['t1'.hashCode]);
      expect(taskRepo.deletedTasks, [('u1', 't1')]);
    });

    test('toggleTaskCompletion cancels local alert only when marked completed',
        () async {
      await useCases.toggleTaskCompletion(
        userId: 'u1',
        taskId: 't1',
        isCompleted: false,
      );
      expect(scheduler.cancelledIds, isEmpty);

      await useCases.toggleTaskCompletion(
        userId: 'u1',
        taskId: 't1',
        isCompleted: true,
      );
      expect(scheduler.cancelledIds, ['t1'.hashCode]);
    });

    test('updateTaskReminder updates store, cancels old alert, and reschedules',
        () async {
      final oldTime = DateTime(2026, 12, 20, 12, 0);
      final newTime = DateTime(2026, 12, 20, 18, 0);
      final notification = TaskNotification(
        id: 'n1',
        taskId: 't1',
        notificationTime: oldTime,
      );

      await useCases.updateTaskReminder(
        userId: 'u1',
        notification: notification,
        taskTitle: 'Updated Title',
        newTime: newTime,
      );

      expect(notificationRepo.updated.single.notificationTime, newTime);
      expect(scheduler.cancelledIds, ['t1'.hashCode]);
      expect(scheduler.scheduled.single.$2, 'Updated Title');
      expect(scheduler.scheduled.single.$3, newTime);
    });

    test('batchDeleteTasks and deleteAllNotifications clean up storage and alerts',
        () async {
      await useCases.batchDeleteTasks(userId: 'u1', taskIds: ['t1', 't2']);
      expect(notificationRepo.batchDeleted.single.$2, ['t1', 't2']);
      expect(taskRepo.batchDeletes.single.$2, ['t1', 't2']);
      expect(scheduler.cancelAllCount, 1);

      await useCases.deleteAllNotifications(userId: 'u1');
      expect(notificationRepo.deletedAll, ['u1']);
      expect(scheduler.cancelAllCount, 2);
    });
  });

  group('Firestore mappers', () {
    test('FirestoreTaskMapper converts Timestamp and ISO strings cleanly', () {
      final date = DateTime(2026, 12, 20, 14, 30);
      final task = Task(
        id: 't1',
        title: 'Title',
        description: 'Desc',
        priority: 'Medium',
        date: date,
        isCompleted: true,
      );

      final json = FirestoreTaskMapper.toJson(task);
      expect(json['date'], isA<Timestamp>());
      expect(FirestoreTaskMapper.fromJson(json), task);

      final stringJson = {
        ...json,
        'date': date.toIso8601String(),
      };
      expect(FirestoreTaskMapper.fromJson(stringJson), task);
    });

    test('FirestoreNotificationMapper converts Timestamp cleanly', () {
      final time = DateTime(2026, 12, 21, 9, 0);
      final notification = TaskNotification(
        id: 'n1',
        taskId: 't1',
        notificationTime: time,
        isActive: true,
        isTriggered: true,
      );

      final json = FirestoreNotificationMapper.toJson(notification);
      expect(json['notificationTime'], isA<Timestamp>());
      expect(FirestoreNotificationMapper.fromJson(json), notification);
    });
  });
}
