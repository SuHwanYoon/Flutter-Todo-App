import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';

DateTime _parseTimestamp(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.parse(value);
  throw ArgumentError('Invalid date format: $value');
}

/// [Task] 엔티티와 Firestore 문서 JSON(Timestamp 포함) 간의 변환기입니다.
class FirestoreTaskMapper {
  static Task fromJson(Map<String, Object?> json) {
    return Task(
      id: (json['id'] as String?) ?? '',
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
      date: _parseTimestamp(json['date']),
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }

  static Map<String, Object?> toJson(Task task) {
    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'priority': task.priority,
      'date': Timestamp.fromDate(task.date),
      'isCompleted': task.isCompleted,
    };
  }
}

/// [TaskNotification] 엔티티와 Firestore 문서 JSON(Timestamp 포함) 간의 변환기입니다.
class FirestoreNotificationMapper {
  static TaskNotification fromJson(Map<String, dynamic> json) {
    return TaskNotification(
      id: (json['id'] as String?) ?? '',
      taskId: json['taskId'] as String,
      notificationTime: _parseTimestamp(json['notificationTime']),
      isActive: (json['isActive'] as bool?) ?? true,
      isTriggered: (json['isTriggered'] as bool?) ?? false,
    );
  }

  static Map<String, dynamic> toJson(TaskNotification notification) {
    return {
      'id': notification.id,
      'taskId': notification.taskId,
      'notificationTime': Timestamp.fromDate(notification.notificationTime),
      'isActive': notification.isActive,
      'isTriggered': notification.isTriggered,
    };
  }
}
