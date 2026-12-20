import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';

/// 할 일(Task) 저장소에 대한 도메인 인터페이스입니다.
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
