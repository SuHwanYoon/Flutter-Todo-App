import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/notifications/local_notification_scheduler.dart';
import 'package:flutter_todo_app/core/notifications/notification_helper.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/task_management/data/datasources/local/app_database.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/firestore_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/firestore_task_repository.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/local_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/local_task_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'task_providers.g.dart';

/// 로컬 알림 스케줄러 구현체를 제공하는 Provider입니다.
@Riverpod(keepAlive: true)
LocalNotificationScheduler localNotificationScheduler(Ref ref) {
  return const AwesomeNotificationScheduler();
}

/// 현재 세션(게스트 vs 로그인)에 맞는 [TaskRepository]를 제공합니다.
@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) {
  if (ref.watch(isGuestSessionProvider)) {
    return LocalTaskRepository(ref.watch(appDatabaseProvider));
  }
  return FirestoreTaskRepository(FirebaseFirestore.instance);
}

/// 현재 세션(게스트 vs 로그인)에 맞는 [TaskNotificationRepository]를 제공합니다.
@Riverpod(keepAlive: true)
TaskNotificationRepository taskNotificationRepository(Ref ref) {
  if (ref.watch(isGuestSessionProvider)) {
    return LocalNotificationRepository(ref.watch(appDatabaseProvider));
  }
  return FirestoreNotificationRepository(FirebaseFirestore.instance);
}

@riverpod
Stream<List<Task>> loadTasks(Ref ref, String userId) {
  return ref.watch(taskRepositoryProvider).loadTasks(userId);
}

@riverpod
Stream<List<Task>> loadCompletedTasks(Ref ref, String userId) {
  return ref.watch(taskRepositoryProvider).loadCompletedTasks(userId);
}

@riverpod
Stream<List<Task>> loadIncompleteTasks(Ref ref, String userId) {
  return ref.watch(taskRepositoryProvider).loadIncompleteTasks(userId);
}

@riverpod
Stream<TaskNotification?> taskNotification(
  Ref ref, {
  required String userId,
  required String taskId,
}) {
  return ref
      .watch(taskNotificationRepositoryProvider)
      .watchNotificationsForTask(userId: userId, taskId: taskId)
      .map((notifications) => notifications.isEmpty ? null : notifications.first);
}

@riverpod
Stream<List<TaskNotification>> loadNotifications(Ref ref, String userId) {
  return ref
      .watch(taskNotificationRepositoryProvider)
      .watchAllNotifications(userId: userId);
}
