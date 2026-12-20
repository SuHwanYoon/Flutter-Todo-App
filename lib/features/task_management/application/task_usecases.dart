import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_todo_app/core/notifications/local_notification_scheduler.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'task_usecases.g.dart';

/// 할 일 저장소, 알림 저장소, 로컬 알림 스케줄러 간의 복합 비즈니스 흐름을 조합하는 Application 유즈케이스입니다.
class TaskUseCases {
  const TaskUseCases({
    required TaskRepository taskRepository,
    required TaskNotificationRepository notificationRepository,
    required LocalNotificationScheduler notificationScheduler,
  }) : _taskRepository = taskRepository,
       _notificationRepository = notificationRepository,
       _notificationScheduler = notificationScheduler;

  final TaskRepository _taskRepository;
  final TaskNotificationRepository _notificationRepository;
  final LocalNotificationScheduler _notificationScheduler;

  /// 할 일을 추가하고, 예약 시간이 있으면 알림 저장 및 로컬 스케줄링까지 함께 처리합니다.
  Future<String> createTask({
    required String userId,
    required Task task,
    DateTime? notificationTime,
    String reminderBody = "Don't forget!",
  }) async {
    final taskId = await _taskRepository.addTask(task: task, userId: userId);

    if (notificationTime != null) {
      final notification = TaskNotification(
        taskId: taskId,
        notificationTime: notificationTime,
      );
      await _notificationRepository.addNotification(
        userId: userId,
        notification: notification,
      );
      await _notificationScheduler.scheduleNotification(
        id: taskId.hashCode,
        title: task.title,
        scheduledTime: notificationTime,
        body: reminderBody,
        payload: taskId,
      );
    }

    return taskId;
  }

  /// 할 일과 연관된 알림 기록 및 로컬 예약 알림을 함께 삭제합니다.
  Future<void> deleteTask({
    required String userId,
    required String taskId,
  }) async {
    await _notificationRepository.deleteNotificationsForTask(
      userId: userId,
      taskId: taskId,
    );
    await _notificationScheduler.cancelNotification(taskId.hashCode);
    await _taskRepository.deleteTask(taskId: taskId, userId: userId);
  }

  /// 여러 할 일과 연관된 알림 기록 및 로컬 예약 알림을 일괄 삭제합니다.
  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    await _notificationRepository.batchDeleteNotificationsForTasks(
      userId: userId,
      taskIds: taskIds,
    );
    await _notificationScheduler.cancelAllNotifications();
    await _taskRepository.batchDeleteTasks(userId: userId, taskIds: taskIds);
  }

  /// 할 일 완료 상태를 전환하고, 완료 처리 시 해당 로컬 알림을 취소합니다.
  Future<void> toggleTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    await _taskRepository.updateTaskCompletion(
      userId: userId,
      taskId: taskId,
      isCompleted: isCompleted,
    );
    if (isCompleted) {
      await _notificationScheduler.cancelNotification(taskId.hashCode);
    }
  }

  /// 알림 시간을 수정하고 기존 로컬 알림을 취소한 뒤 새 시간으로 재스케줄링합니다.
  Future<void> updateTaskReminder({
    required String userId,
    required TaskNotification notification,
    required String taskTitle,
    required DateTime newTime,
    String reminderBody = "Don't forget!",
  }) async {
    final updatedNotification = notification.copyWith(
      notificationTime: newTime,
    );
    await _notificationRepository.updateNotification(
      userId: userId,
      notificationId: notification.id,
      notification: updatedNotification,
    );
    await _notificationScheduler.cancelNotification(
      notification.taskId.hashCode,
    );
    await _notificationScheduler.scheduleNotification(
      id: notification.taskId.hashCode,
      title: taskTitle,
      scheduledTime: newTime,
      body: reminderBody,
      payload: notification.taskId,
    );
  }

  /// 단일 알림 기록을 삭제하고 해당 로컬 예약 알림을 취소합니다.
  Future<void> deleteNotification({
    required String userId,
    required TaskNotification notification,
  }) async {
    await _notificationRepository.deleteNotification(
      userId: userId,
      notificationId: notification.id,
    );
    await _notificationScheduler.cancelNotification(
      notification.taskId.hashCode,
    );
  }

  /// 사용자의 모든 알림 기록을 삭제하고 예약·표시된 로컬 알림을 모두 정리합니다.
  Future<void> deleteAllNotifications({required String userId}) async {
    await _notificationRepository.deleteAllNotifications(userId: userId);
    await _notificationScheduler.cancelAllNotifications();
  }
}

@Riverpod(keepAlive: true)
TaskUseCases taskUseCases(Ref ref) {
  return TaskUseCases(
    taskRepository: ref.watch(taskRepositoryProvider),
    notificationRepository: ref.watch(taskNotificationRepositoryProvider),
    notificationScheduler: ref.watch(localNotificationSchedulerProvider),
  );
}
