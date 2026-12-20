/// 로컬 알림 스케줄링·취소·배지·권한 처리를 추상화한 인터페이스입니다.
/// Domain/Application 레이어가 특정 알림 플러그인에 직접 결합되지 않도록 분리합니다.
abstract interface class LocalNotificationScheduler {
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required DateTime scheduledTime,
    String body = "Don't forget!",
    String? payload,
  });

  Future<void> cancelNotification(int id);

  Future<void> cancelAllNotifications();

  Future<void> clearDisplayedNotificationsAndResetBadge();

  Future<void> syncBadgeWithDisplayedNotifications();

  Future<bool> requestNotificationPermission();

  Future<bool> canScheduleExactAlarms();

  Future<void> openExactAlarmSettings();
}
