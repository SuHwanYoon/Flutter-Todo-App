import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_notification.freezed.dart';

/// 할 일 알림(TaskNotification) 도메인 엔티티입니다.
/// 외부 DB(Firestore Timestamp 등) 직렬화 의존성 없이 순수 Dart 데이터만 표현합니다.
@freezed
abstract class TaskNotification with _$TaskNotification {
  const factory TaskNotification({
    @Default('') String id,
    required String taskId,
    required DateTime notificationTime,
    @Default(true) bool isActive,
    @Default(false) bool isTriggered,
  }) = _TaskNotification;
}
