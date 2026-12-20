import 'dart:typed_data';

import 'package:awesome_notifications/awesome_notifications_method_channel.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/core/notifications/notification_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const awesomeChannel = MethodChannel('awesome_notifications');
  const iosBadgeChannel = MethodChannel('com.flutter_todo_app/badge');

  late List<MethodCall> awesomeCalls;
  late List<MethodCall> iosBadgeCalls;
  late int simulatedDeliveredCount;
  late List<int> simulatedAndroidActiveIds;

  setUp(() {
    awesomeCalls = [];
    iosBadgeCalls = [];
    simulatedDeliveredCount = 0;
    simulatedAndroidActiveIds = [];
    AwesomeNotificationsPlatform.instance = MethodChannelAwesomeNotifications();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(awesomeChannel, (call) async {
      awesomeCalls.add(call);
      switch (call.method) {
        case 'getAllActiveNotificationIds':
          return Int32List.fromList(simulatedAndroidActiveIds);
        case 'createNewNotification':
          return true;
        case 'getBadgeCount':
          return 5;
        default:
          return null;
      }
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(iosBadgeChannel, (call) async {
      iosBadgeCalls.add(call);
      switch (call.method) {
        case 'syncBadgeWithDeliveredNotifications':
          return simulatedDeliveredCount;
        case 'clearAllDeliveredAndResetBadge':
          simulatedDeliveredCount = 0;
          return null;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    NotificationHelper.debugPlatformOverride = null;
    AwesomeNotificationsPlatform.resetInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(awesomeChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(iosBadgeChannel, null);
  });

  group('NotificationHelper badge sync', () {
    test('iOS resets badge to 0 when delivered count is 0', () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
      simulatedDeliveredCount = 0;

      await NotificationHelper.syncBadgeWithDisplayedNotifications();

      expect(
        iosBadgeCalls.map((c) => c.method),
        contains('syncBadgeWithDeliveredNotifications'),
      );
      expect(awesomeCalls.map((c) => c.method), contains('resetBadge'));
      expect(
        awesomeCalls.where((c) => c.method == 'setBadgeCount'),
        isEmpty,
      );
    });

    test('iOS sets badge to exact delivered count when > 0', () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
      simulatedDeliveredCount = 3;

      await NotificationHelper.syncBadgeWithDisplayedNotifications();

      expect(
        iosBadgeCalls.map((c) => c.method),
        contains('syncBadgeWithDeliveredNotifications'),
      );
      final setBadgeCall = awesomeCalls.firstWhere(
        (c) => c.method == 'setBadgeCount',
      );
      expect(setBadgeCall.arguments, 3);
    });

    test('Android sets badge to active status bar notification count', () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.android;
      simulatedAndroidActiveIds = [101, 202];

      await NotificationHelper.syncBadgeWithDisplayedNotifications();

      expect(
        awesomeCalls.map((c) => c.method),
        contains('getAllActiveNotificationIds'),
      );
      final setBadgeCall = awesomeCalls.firstWhere(
        (c) => c.method == 'setBadgeCount',
      );
      expect(setBadgeCall.arguments, 2);
      expect(iosBadgeCalls, isEmpty);
    });
  });

  group('NotificationHelper clear & cancel', () {
    test('clearDisplayedNotificationsAndResetBadge clears iOS delivered and resets badge',
        () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
      simulatedDeliveredCount = 5;

      await NotificationHelper.clearDisplayedNotificationsAndResetBadge();

      expect(
        awesomeCalls.map((c) => c.method),
        containsAll(['dismissAllNotifications', 'resetBadge']),
      );
      expect(
        iosBadgeCalls.map((c) => c.method),
        contains('clearAllDeliveredAndResetBadge'),
      );
      expect(simulatedDeliveredCount, 0);
    });

    test('cancelAllNotifications cancels all and resets badge on iOS', () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
      simulatedDeliveredCount = 5;

      await NotificationHelper.cancelAllNotifications();

      expect(
        awesomeCalls.map((c) => c.method),
        containsAll([
          'cancelAllNotifications',
          'dismissAllNotifications',
          'resetBadge',
        ]),
      );
      expect(
        iosBadgeCalls.map((c) => c.method),
        contains('clearAllDeliveredAndResetBadge'),
      );
    });

    test('scheduleNotification re-syncs badge on iOS so future schedule does not bump badge',
        () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
      simulatedDeliveredCount = 0;

      await NotificationHelper.scheduleNotification(
        id: 42,
        title: 'Future Task',
        scheduledTime: DateTime.now().add(const Duration(hours: 2)),
        payload: 'task-42',
      );

      expect(
        awesomeCalls.map((c) => c.method),
        containsAll(['createNewNotification', 'resetBadge']),
      );
      expect(
        iosBadgeCalls.map((c) => c.method),
        contains('syncBadgeWithDeliveredNotifications'),
      );
    });

    test('scheduleNotification skips past time', () async {
      NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;

      await NotificationHelper.scheduleNotification(
        id: 99,
        title: 'Past Task',
        scheduledTime: DateTime.now().subtract(const Duration(minutes: 5)),
        payload: 'task-99',
      );

      expect(awesomeCalls, isEmpty);
      expect(iosBadgeCalls, isEmpty);
    });
  });
}
