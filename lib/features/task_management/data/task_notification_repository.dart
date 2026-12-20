import 'package:flutter_todo_app/features/task_management/domain/task_notification.dart';

/// 할 일 알림(TaskNotification) 저장소에 대한 공통 인터페이스입니다.
/// 로그인 사용자는 Firestore, 게스트 사용자는 Drift 로컬 저장소를 통해 동일한 계약을 구현합니다.
abstract interface class TaskNotificationRepository {
  Future<void> addNotification({
    required String userId,
    required TaskNotification notification,
  });

  Future<TaskNotification?> getNotificationForTask({
    required String userId,
    required String taskId,
  });

  Stream<List<TaskNotification>> watchNotificationsForTask({
    required String userId,
    required String taskId,
  });

  Stream<List<TaskNotification>> watchAllNotifications({
    required String userId,
  });

  Future<void> updateNotification({
    required String userId,
    required String notificationId,
    required TaskNotification notification,
  });

  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  });

  Future<void> deleteNotificationsForTask({
    required String userId,
    required String taskId,
  });

  Future<void> markAsTriggered({
    required String userId,
    required String notificationId,
  });

  Future<List<TaskNotification>> getAllNotifications({
    required String userId,
  });

  Future<void> batchDeleteNotificationsForTasks({
    required String userId,
    required List<String> taskIds,
  });

  Future<void> deleteAllNotifications({required String userId});
}
