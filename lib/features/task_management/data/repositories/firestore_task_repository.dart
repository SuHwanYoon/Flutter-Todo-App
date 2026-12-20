import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_todo_app/features/task_management/data/mappers/firestore_mappers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';

/// Cloud Firestore를 사용하는 [TaskRepository] 구현체입니다.
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksRef(String userId) {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  @override
  Future<String> addTask({required Task task, required String userId}) async {
    final docRef = await _tasksRef(userId).add(FirestoreTaskMapper.toJson(task));
    await docRef.update({'id': docRef.id});
    return docRef.id;
  }

  @override
  Future<void> updateTask({
    required Task task,
    required String taskId,
    required String userId,
  }) async {
    await _tasksRef(userId).doc(taskId).update(FirestoreTaskMapper.toJson(task));
  }

  @override
  Stream<List<Task>> loadTasks(String userId) {
    return _tasksRef(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => FirestoreTaskMapper.fromJson(doc.data()))
              .toList(),
        );
  }

  @override
  Stream<List<Task>> loadCompletedTasks(String userId) {
    return loadTasks(userId).map(
      (tasks) => tasks.where((task) => task.isCompleted).toList(),
    );
  }

  @override
  Stream<List<Task>> loadIncompleteTasks(String userId) {
    return loadTasks(userId).map(
      (tasks) => tasks.where((task) => !task.isCompleted).toList(),
    );
  }

  @override
  Future<void> deleteTask({
    required String taskId,
    required String userId,
  }) async {
    await _tasksRef(userId).doc(taskId).delete();
  }

  @override
  Future<void> updateTaskCompletion({
    required String? userId,
    required String taskId,
    required bool isCompleted,
  }) async {
    if (userId == null) return;
    await _tasksRef(userId).doc(taskId).update({'isCompleted': isCompleted});
  }

  @override
  Future<void> deleteUserData({required String userId}) async {
    final userDocRef = _firestore.collection('users').doc(userId);

    final tasksSnapshot = await userDocRef.collection('tasks').get();
    for (final doc in tasksSnapshot.docs) {
      await doc.reference.delete();
    }

    final notificationsSnapshot =
        await userDocRef.collection('notifications').get();
    for (final doc in notificationsSnapshot.docs) {
      await doc.reference.delete();
    }

    final userDoc = await userDocRef.get();
    if (userDoc.exists) {
      await userDocRef.delete();
    }
  }

  @override
  Future<void> batchUpdateTasksCompletion({
    required String userId,
    required List<String> taskIds,
    required bool isCompleted,
  }) async {
    final batch = _firestore.batch();
    final tasksCollection = _tasksRef(userId);

    for (final taskId in taskIds) {
      batch.update(tasksCollection.doc(taskId), {'isCompleted': isCompleted});
    }
    await batch.commit();
  }

  @override
  Future<void> batchDeleteTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    final batch = _firestore.batch();
    final tasksCollection = _tasksRef(userId);

    for (final taskId in taskIds) {
      batch.delete(tasksCollection.doc(taskId));
    }
    await batch.commit();
  }
}
