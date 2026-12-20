import 'dart:async';

import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/application/task_usecases.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'task_controller.g.dart';

/// [TaskController]는 Presentation 레이어에서 할 일·알림 관련 액션을 수행하고
/// 비동기 UI 상태([AsyncValue])를 관리합니다.
@riverpod
class TaskController extends _$TaskController {
  @override
  FutureOr<void> build() {}

  Future<String?> addTask({
    required String userId,
    required Task task,
    DateTime? notificationTime,
    String reminderBody = "Don't forget!",
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).createTask(
            userId: userId,
            task: task,
            notificationTime: notificationTime,
            reminderBody: reminderBody,
          ),
    );
    state = result.hasValue ? const AsyncData(null) : result;
    return result.value;
  }

  Future<void> updateTask({
    required String userId,
    required String taskId,
    required Task task,
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskRepositoryProvider).updateTask(
            userId: userId,
            taskId: taskId,
            task: task,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> deleteTask({
    required String userId,
    required String taskId,
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).deleteTask(
            userId: userId,
            taskId: taskId,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> toggleTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).toggleTaskCompletion(
            userId: userId,
            taskId: taskId,
            isCompleted: isCompleted,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> batchUpdateTasksCompletion({
    required String userId,
    required List<String> taskIds,
    required bool isCompleted,
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskRepositoryProvider).batchUpdateTasksCompletion(
            userId: userId,
            taskIds: taskIds,
            isCompleted: isCompleted,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).batchDeleteTasks(
            userId: userId,
            taskIds: taskIds,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> updateTaskReminder({
    required String userId,
    required TaskNotification notification,
    required String taskTitle,
    required DateTime newTime,
    String reminderBody = "Don't forget!",
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).updateTaskReminder(
            userId: userId,
            notification: notification,
            taskTitle: taskTitle,
            newTime: newTime,
            reminderBody: reminderBody,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> deleteNotification({
    required String userId,
    required TaskNotification notification,
  }) async {
    await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).deleteNotification(
            userId: userId,
            notification: notification,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> deleteAllNotifications({required String userId}) async {
    await AsyncValue.guard(
      () => ref.read(taskUseCasesProvider).deleteAllNotifications(
            userId: userId,
          ),
    );
    state = const AsyncData(null);
  }

  Future<void> clearDisplayedNotificationsAndResetBadge() async {
    await ref
        .read(localNotificationSchedulerProvider)
        .clearDisplayedNotificationsAndResetBadge();
  }

  Future<bool> requestNotificationPermission() {
    return ref
        .read(localNotificationSchedulerProvider)
        .requestNotificationPermission();
  }

  Future<bool> canScheduleExactAlarms() {
    return ref
        .read(localNotificationSchedulerProvider)
        .canScheduleExactAlarms();
  }

  Future<void> openExactAlarmSettings() {
    return ref
        .read(localNotificationSchedulerProvider)
        .openExactAlarmSettings();
  }
}
