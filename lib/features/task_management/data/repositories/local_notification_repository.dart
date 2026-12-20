import 'package:drift/drift.dart';
import 'package:flutter_todo_app/features/task_management/data/datasources/local/app_database.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';

/// Drift(SQLite)를 사용해 게스트 사용자의 알림 정보를 기기 로컬에 저장하는 구현체입니다.
class LocalNotificationRepository implements TaskNotificationRepository {
  LocalNotificationRepository(this._db);

  final AppDatabase _db;

  static TaskNotification _toDomain(LocalNotificationRow row) {
    return TaskNotification(
      id: row.id,
      taskId: row.taskId,
      notificationTime: row.notificationTime,
      isActive: row.isActive,
      isTriggered: row.isTriggered,
    );
  }

  @override
  Future<void> addNotification({
    required String userId,
    required TaskNotification notification,
  }) async {
    final id = notification.id.isEmpty ? generateLocalId() : notification.id;
    await _db.into(_db.localNotifications).insert(
          LocalNotificationsCompanion.insert(
            id: id,
            taskId: notification.taskId,
            notificationTime: notification.notificationTime,
            isActive: Value(notification.isActive),
            isTriggered: Value(notification.isTriggered),
          ),
        );
  }

  @override
  Future<TaskNotification?> getNotificationForTask({
    required String userId,
    required String taskId,
  }) async {
    final query = _db.select(_db.localNotifications)
      ..where((n) => n.taskId.equals(taskId))
      ..limit(1);
    final row = await query.getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Stream<List<TaskNotification>> watchNotificationsForTask({
    required String userId,
    required String taskId,
  }) {
    final query = _db.select(_db.localNotifications)
      ..where((n) => n.taskId.equals(taskId));
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<TaskNotification>> watchAllNotifications({
    required String userId,
  }) {
    return _db
        .select(_db.localNotifications)
        .watch()
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> updateNotification({
    required String userId,
    required String notificationId,
    required TaskNotification notification,
  }) async {
    await (_db.update(_db.localNotifications)
          ..where((n) => n.id.equals(notificationId)))
        .write(
      LocalNotificationsCompanion(
        taskId: Value(notification.taskId),
        notificationTime: Value(notification.notificationTime),
        isActive: Value(notification.isActive),
        isTriggered: Value(notification.isTriggered),
      ),
    );
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    await (_db.delete(_db.localNotifications)
          ..where((n) => n.id.equals(notificationId)))
        .go();
  }

  @override
  Future<void> deleteNotificationsForTask({
    required String userId,
    required String taskId,
  }) async {
    await (_db.delete(_db.localNotifications)
          ..where((n) => n.taskId.equals(taskId)))
        .go();
  }

  @override
  Future<void> markAsTriggered({
    required String userId,
    required String notificationId,
  }) async {
    await (_db.update(_db.localNotifications)
          ..where((n) => n.id.equals(notificationId)))
        .write(const LocalNotificationsCompanion(isTriggered: Value(true)));
  }

  @override
  Future<List<TaskNotification>> getAllNotifications({
    required String userId,
  }) async {
    final rows = await _db.select(_db.localNotifications).get();
    return rows.map(_toDomain).toList();
  }

  @override
  Future<void> batchDeleteNotificationsForTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    if (taskIds.isEmpty) return;
    await (_db.delete(_db.localNotifications)
          ..where((n) => n.taskId.isIn(taskIds)))
        .go();
  }

  @override
  Future<void> deleteAllNotifications({required String userId}) async {
    await _db.delete(_db.localNotifications).go();
  }
}
