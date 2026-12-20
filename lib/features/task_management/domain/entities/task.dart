import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';

/// 할 일(Task) 도메인 엔티티입니다.
/// 외부 DB(Firestore Timestamp 등) 직렬화 의존성 없이 순수 Dart 데이터만 표현합니다.
@freezed
abstract class Task with _$Task {
  const factory Task({
    @Default('') String id,
    required String title,
    required String description,
    required String priority,
    required DateTime date,
    @Default(false) bool isCompleted,
  }) = _Task;
}
