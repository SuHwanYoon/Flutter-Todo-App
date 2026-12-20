import 'dart:async';

import 'package:flutter_todo_app/core/l10n/app_localizations.dart';
import 'package:flutter_todo_app/core/l10n/locale_provider.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_constants.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_controller.g.dart';

/// [AuthController]는 인증 관련 상태를 관리하고 비즈니스 로직을 처리합니다.
@Riverpod(keepAlive: true)
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    return null;
  }

  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .createUserWithEmailAndPassword(email, password),
    );
  }

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(authRepositoryProvider)
          .signInWithEmailAndPassword(email, password),
    );
    await _onFirebaseSignInSuccess();
  }

  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInWithGoogle(),
    );
    await _onFirebaseSignInSuccess();
  }

  Future<void> signInWithApple() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInWithApple(),
    );
    await _onFirebaseSignInSuccess();
  }

  Future<void> _onFirebaseSignInSuccess() async {
    if (state.hasError) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    await ref.read(guestModeProvider.notifier).exitGuestMode();
    await _rescheduleNotifications(user.uid);
  }

  /// 게스트 모드로 진입하고 로컬에 저장된 미래 알림을 재스케줄링합니다.
  Future<void> enterGuestMode() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(guestModeProvider.notifier).enterGuestMode();
      await _rescheduleNotifications(guestUserId);
    });
  }

  /// 게스트 모드를 종료하고 로그인 화면으로 이동합니다.
  /// 로컬 Drift 할 일/알림 데이터는 기기에 유지하고, 예약된 시스템 알림만 취소합니다.
  Future<void> exitGuestMode() async {
    state = const AsyncLoading();
    await ref.read(localNotificationSchedulerProvider).cancelAllNotifications();
    state = await AsyncValue.guard(
      () => ref.read(guestModeProvider.notifier).exitGuestMode(),
    );
  }

  /// 게스트 사용자의 기기 내 로컬 할 일, 알림 데이터 및 예약된 시스템 알림을 모두 삭제합니다.
  Future<void> clearGuestData() async {
    state = const AsyncLoading();
    await ref.read(localNotificationSchedulerProvider).cancelAllNotifications();
    state = await AsyncValue.guard(
      () => ref.read(taskRepositoryProvider).deleteUserData(
            userId: guestUserId,
          ),
    );
  }

  Future<void> signOut() async {
    final authRepository = ref.read(authRepositoryProvider);
    state = const AsyncLoading();

    await ref.read(localNotificationSchedulerProvider).cancelAllNotifications();
    state = await AsyncValue.guard(authRepository.signOut);

    if (!state.hasError) {
      ref.invalidate(currentUserProvider);
      ref.invalidateSelf();
    }
  }

  Future<void> _rescheduleNotifications(String userId) async {
    final notificationRepository = ref.read(taskNotificationRepositoryProvider);
    final scheduler = ref.read(localNotificationSchedulerProvider);
    final notifications = await notificationRepository.getAllNotifications(
      userId: userId,
    );

    final l10n = lookupAppLocalizations(
      resolveEffectiveLocale(overrideLocale: ref.read(appLocaleProvider)),
    );
    final now = DateTime.now();
    for (final notification in notifications) {
      if (notification.notificationTime.isAfter(now)) {
        await scheduler.scheduleNotification(
          id: notification.taskId.hashCode,
          title: l10n.notificationReminderTitle,
          scheduledTime: notification.notificationTime,
          body: l10n.notificationReminderBody,
          payload: notification.taskId,
        );
      }
    }
  }

  Future<void> deleteAccount({required String password}) async {
    state = const AsyncLoading();

    final user = ref.read(currentUserProvider);
    if (user == null) {
      state = AsyncError('User not found', StackTrace.current);
      return;
    }

    final userId = user.uid;
    final authRepository = ref.read(authRepositoryProvider);

    try {
      await authRepository.reauthenticate(password);
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      return;
    }

    state = await AsyncValue.guard(() async {
      await ref
          .read(localNotificationSchedulerProvider)
          .cancelAllNotifications();

      await ref.read(taskRepositoryProvider).deleteUserData(userId: userId);
      await authRepository.deleteAccount();
    });

    if (!state.hasError) {
      ref.invalidate(currentUserProvider);
      ref.invalidateSelf();
    }
  }
}
