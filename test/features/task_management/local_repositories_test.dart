import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/features/task_management/data/datasources/local/app_database.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/local_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/local_task_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';

void main() {
  late AppDatabase db;
  late LocalTaskRepository taskRepo;
  late LocalNotificationRepository notificationRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    taskRepo = LocalTaskRepository(db);
    notificationRepo = LocalNotificationRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('LocalTaskRepository', () {
    test('adds, loads in descending date order, and filters completion',
        () async {
      final older = DateTime(2026, 12, 19, 10, 0);
      final newer = DateTime(2026, 12, 20, 10, 0);

      final id1 = await taskRepo.addTask(
        userId: 'guest',
        task: Task(
          title: 'Older incomplete',
          description: 'Desc 1',
          priority: 'Low',
          date: older,
        ),
      );
      final id2 = await taskRepo.addTask(
        userId: 'guest',
        task: Task(
          title: 'Newer completed',
          description: 'Desc 2',
          priority: 'High',
          date: newer,
          isCompleted: true,
        ),
      );

      expect(id1, isNotEmpty);
      expect(id2, isNotEmpty);
      expect(id1, isNot(id2));

      final all = await taskRepo.loadTasks('guest').first;
      expect(all.map((t) => t.id), [id2, id1]);

      final completed = await taskRepo.loadCompletedTasks('guest').first;
      expect(completed.map((t) => t.id), [id2]);

      final incomplete = await taskRepo.loadIncompleteTasks('guest').first;
      expect(incomplete.map((t) => t.id), [id1]);
    });

    test('updates task fields, completion, and batch operations', () async {
      final date = DateTime(2026, 12, 20, 9, 0);
      final id1 = await taskRepo.addTask(
        userId: 'guest',
        task: Task(
          title: 'Task 1',
          description: 'D1',
          priority: 'Medium',
          date: date,
        ),
      );
      final id2 = await taskRepo.addTask(
        userId: 'guest',
        task: Task(
          title: 'Task 2',
          description: 'D2',
          priority: 'Low',
          date: date.add(const Duration(hours: 1)),
        ),
      );

      await taskRepo.updateTask(
        userId: 'guest',
        taskId: id1,
        task: Task(
          id: id1,
          title: 'Updated Task 1',
          description: 'Updated D1',
          priority: 'High',
          date: date,
        ),
      );
      await taskRepo.batchUpdateTasksCompletion(
        userId: 'guest',
        taskIds: [id1, id2],
        isCompleted: true,
      );

      final allAfterUpdate = await taskRepo.loadTasks('guest').first;
      expect(allAfterUpdate.firstWhere((t) => t.id == id1).title, 'Updated Task 1');
      expect(allAfterUpdate.every((t) => t.isCompleted), isTrue);

      await taskRepo.batchDeleteTasks(userId: 'guest', taskIds: [id1]);
      final remaining = await taskRepo.loadTasks('guest').first;
      expect(remaining.map((t) => t.id), [id2]);
    });

    test('deleteUserData clears both tasks and notifications', () async {
      final taskId = await taskRepo.addTask(
        userId: 'guest',
        task: Task(
          title: 'Task',
          description: 'Desc',
          priority: 'Low',
          date: DateTime(2026, 12, 20),
        ),
      );
      await notificationRepo.addNotification(
        userId: 'guest',
        notification: TaskNotification(
          taskId: taskId,
          notificationTime: DateTime(2026, 12, 20, 12, 0),
        ),
      );

      await taskRepo.deleteUserData(userId: 'guest');

      expect(await taskRepo.loadTasks('guest').first, isEmpty);
      expect(await notificationRepo.getAllNotifications(userId: 'guest'), isEmpty);
    });
  });

  group('LocalNotificationRepository', () {
    test('supports CRUD, trigger updates, and batch delete by taskIds',
        () async {
      final time = DateTime(2026, 12, 21, 9, 30);
      await notificationRepo.addNotification(
        userId: 'guest',
        notification: TaskNotification(
          taskId: 'task-a',
          notificationTime: time,
        ),
      );
      await notificationRepo.addNotification(
        userId: 'guest',
        notification: TaskNotification(
          taskId: 'task-b',
          notificationTime: time.add(const Duration(hours: 1)),
        ),
      );

      final fetched = await notificationRepo.getNotificationForTask(
        userId: 'guest',
        taskId: 'task-a',
      );
      expect(fetched, isNotNull);
      expect(fetched!.isTriggered, isFalse);

      await notificationRepo.markAsTriggered(
        userId: 'guest',
        notificationId: fetched.id,
      );
      final updated = await notificationRepo.getNotificationForTask(
        userId: 'guest',
        taskId: 'task-a',
      );
      expect(updated!.isTriggered, isTrue);

      final allWatched =
          await notificationRepo.watchAllNotifications(userId: 'guest').first;
      expect(allWatched.length, 2);

      await notificationRepo.batchDeleteNotificationsForTasks(
        userId: 'guest',
        taskIds: ['task-a'],
      );
      final remaining =
          await notificationRepo.getAllNotifications(userId: 'guest');
      expect(remaining.map((n) => n.taskId), ['task-b']);
    });
  });
}
