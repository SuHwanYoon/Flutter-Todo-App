import 'package:flutter_todo_app/features/task_management/domain/task.dart';

/// 할 일(Task) 저장소에 대한 공통 인터페이스입니다.
/// 로그인 사용자는 Firestore, 게스트 사용자는 Drift 로컬 저장소를 통해 동일한 계약을 구현합니다.
abstract interface class TaskRepository {
  Future<String> addTask({required Task task, required String userId});

  Future<void> updateTask({
    required Task task,
    required String taskId,
    required String userId,
  });

  Stream<List<Task>> loadTasks(String userId);

  Stream<List<Task>> loadCompletedTasks(String userId);

  Stream<List<Task>> loadIncompleteTasks(String userId);

  Future<void> deleteTask({
    required String taskId,
    required String userId,
  });

  Future<void> updateTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  });

  Future<void> deleteUserData({required String userId});

  Future<void> batchUpdateTasksCompletion({
    required String userId,
    required List<String> taskIds,
    required bool isCompleted,
  });

  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  });
}
