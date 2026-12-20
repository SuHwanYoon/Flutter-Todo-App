import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_todo_app/features/task_management/data/mappers/firestore_mappers.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';

/// Cloud Firestore를 사용하는 [TaskNotificationRepository] 구현체입니다.
class FirestoreNotificationRepository implements TaskNotificationRepository {
  const FirestoreNotificationRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<TaskNotification> _notificationsRef(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .withConverter<TaskNotification>(
          fromFirestore: (snapshot, _) =>
              FirestoreNotificationMapper.fromJson(snapshot.data()!),
          toFirestore: (notification, _) =>
              FirestoreNotificationMapper.toJson(notification),
        );
  }

  @override
  Future<void> addNotification({
    required String userId,
    required TaskNotification notification,
  }) async {
    final docRef = _notificationsRef(userId).doc();
    final notificationWithId = notification.copyWith(id: docRef.id);
    await docRef.set(notificationWithId);
  }

  @override
  Future<TaskNotification?> getNotificationForTask({
    required String userId,
    required String taskId,
  }) async {
    final querySnapshot = await _notificationsRef(userId)
        .where('taskId', isEqualTo: taskId)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) return null;
    return querySnapshot.docs.first.data();
  }

  @override
  Stream<List<TaskNotification>> watchNotificationsForTask({
    required String userId,
    required String taskId,
  }) {
    return _notificationsRef(userId)
        .where('taskId', isEqualTo: taskId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<TaskNotification>> watchAllNotifications({
    required String userId,
  }) {
    return _notificationsRef(userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  @override
  Future<void> updateNotification({
    required String userId,
    required String notificationId,
    required TaskNotification notification,
  }) async {
    await _notificationsRef(userId)
        .doc(notificationId)
        .update(FirestoreNotificationMapper.toJson(notification));
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    await _notificationsRef(userId).doc(notificationId).delete();
  }

  @override
  Future<void> deleteNotificationsForTask({
    required String userId,
    required String taskId,
  }) async {
    final querySnapshot = await _notificationsRef(userId)
        .where('taskId', isEqualTo: taskId)
        .get();

    for (final doc in querySnapshot.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Future<void> markAsTriggered({
    required String userId,
    required String notificationId,
  }) async {
    await _notificationsRef(userId).doc(notificationId).update({
      'isTriggered': true,
    });
  }

  @override
  Future<List<TaskNotification>> getAllNotifications({
    required String userId,
  }) async {
    final querySnapshot = await _notificationsRef(userId).get();
    return querySnapshot.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<void> batchDeleteNotificationsForTasks({
    required String userId,
    required List<String> taskIds,
  }) async {
    if (taskIds.isEmpty) return;

    const chunkSize = 30;
    for (var i = 0; i < taskIds.length; i += chunkSize) {
      final chunk = taskIds.sublist(
        i,
        i + chunkSize > taskIds.length ? taskIds.length : i + chunkSize,
      );

      final querySnapshot = await _notificationsRef(userId)
          .where('taskId', whereIn: chunk)
          .get();

      if (querySnapshot.docs.isEmpty) continue;

      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  @override
  Future<void> deleteAllNotifications({required String userId}) async {
    final querySnapshot = await _notificationsRef(userId).get();
    if (querySnapshot.docs.isEmpty) return;

    const batchLimit = 500;
    for (var i = 0; i < querySnapshot.docs.length; i += batchLimit) {
      final end = i + batchLimit > querySnapshot.docs.length
          ? querySnapshot.docs.length
          : i + batchLimit;
      final batch = _firestore.batch();
      for (final doc in querySnapshot.docs.sublist(i, end)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}
