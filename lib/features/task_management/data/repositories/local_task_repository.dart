import 'package:drift/drift.dart';
import 'package:flutter_todo_app/features/task_management/data/datasources/local/app_database.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';

/// Drift(SQLite)를 사용해 게스트 사용자의 할 일을 기기 로컬에 저장하는 구현체입니다.
class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this._db);

  final AppDatabase _db;

  static Task _toDomain(LocalTaskRow row) {
    return Task(
      id: row.id,
      title: row.title,
      description: row.description,
      priority: row.priority,
      date: row.date,
      isCompleted: row.isCompleted,
    );
  }

  @override
  Future<String> addTask({required Task task, required String userId}) async {
    final id = task.id.isEmpty ? generateLocalId() : task.id;
    await _db.into(_db.localTasks).insert(
          LocalTasksCompanion.insert(
            id: id,
            title: task.title,
            description: task.description,
            priority: task.priority,
            date: task.date,
            isCompleted: Value(task.isCompleted),
          ),
        );
    return id;
  }

  @override
  Future<void> updateTask({
    required Task task,
    required String taskId,
    required String userId,
  }) async {
    await (_db.update(_db.localTasks)..where((t) => t.id.equals(taskId))).write(
      LocalTasksCompanion(
        title: Value(task.title),
        description: Value(task.description),
        priority: Value(task.priority),
        date: Value(task.date),
        isCompleted: Value(task.isCompleted),
      ),
    );
  }

  @override
  Stream<List<Task>> loadTasks(String userId) {
    final query = _db.select(_db.localTasks)
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Task>> loadCompletedTasks(String userId) {
    final query = _db.select(_db.localTasks)
      ..where((t) => t.isCompleted.equals(true))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Stream<List<Task>> loadIncompleteTasks(String userId) {
    final query = _db.select(_db.localTasks)
      ..where((t) => t.isCompleted.equals(false))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);
    return query.watch().map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String userId,
  }) async {
    await (_db.delete(_db.localTasks)..where((t) => t.id.equals(taskId))).go();
  }

  @override
  Future<void> updateTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    if (userId == null) return;
    await (_db.update(_db.localTasks)..where((t) => t.id.equals(taskId)))
        .write(LocalTasksCompanion(isCompleted: Value(isCompleted)));
  }

  @override
  Future<void> deleteUserData({required String userId}) async {
    await _db.transaction(() async {
      await _db.delete(_db.localNotifications).go();
      await _db.delete(_db.localTasks).go();
    });
  }

  @override
  Future<void> batchUpdateTasksCompletion({
    required String userId,
    required List<String> taskIds,
    required bool isCompleted,
  }) async {
    if (taskIds.isEmpty) return;
    await (_db.update(_db.localTasks)..where((t) => t.id.isIn(taskIds)))
        .write(LocalTasksCompanion(isCompleted: Value(isCompleted)));
  }

  @override
  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    if (taskIds.isEmpty) return;
    await (_db.delete(_db.localTasks)..where((t) => t.id.isIn(taskIds))).go();
  }
}
