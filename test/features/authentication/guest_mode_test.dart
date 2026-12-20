import 'package:awesome_notifications/awesome_notifications_method_channel.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_todo_app/core/notifications/notification_helper.dart';
import 'package:flutter_todo_app/features/authentication/application/auth_providers.dart';
import 'package:flutter_todo_app/features/authentication/application/guest_session_provider.dart';
import 'package:flutter_todo_app/features/authentication/data/services/session_cleanup_helper.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_constants.dart';
import 'package:flutter_todo_app/features/authentication/domain/entities/auth_user.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/accounts_screen.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/settings_screen.dart';
import 'package:flutter_todo_app/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:flutter_todo_app/features/task_management/application/task_providers.dart';
import 'package:flutter_todo_app/features/task_management/data/datasources/local/app_database.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/local_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/data/repositories/local_task_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/entities/task_notification.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_notification_repository.dart';
import 'package:flutter_todo_app/features/task_management/domain/repositories/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _fakeAuthUser = AuthUser(
  uid: 'firebase-uid-123',
  email: 'user@example.com',
);

class _FakeTaskRepository extends Fake implements TaskRepository {
  final List<String> deletedUserDataIds = [];

  @override
  Future<void> deleteUserData({required String userId}) async {
    deletedUserDataIds.add(userId);
  }
}

class _FakeNotificationRepository extends Fake
    implements TaskNotificationRepository {
  @override
  Future<List<TaskNotification>> getAllNotifications({
    required String userId,
  }) async {
    return const [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const awesomeChannel = MethodChannel('awesome_notifications');
  const iosBadgeChannel = MethodChannel('com.flutter_todo_app/badge');

  setUp(() {
    NotificationHelper.debugPlatformOverride = TargetPlatform.iOS;
    AwesomeNotificationsPlatform.instance = MethodChannelAwesomeNotifications();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(awesomeChannel, (call) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(iosBadgeChannel, (call) async => 0);
  });

  tearDown(() {
    NotificationHelper.debugPlatformOverride = null;
    AwesomeNotificationsPlatform.resetInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(awesomeChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(iosBadgeChannel, null);
  });

  group('Guest session providers', () {
    test('switches repositories and activeUserId when entering and exiting guest mode',
        () async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          appDatabaseProvider.overrideWithValue(db),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(isGuestSessionProvider), isFalse);
      expect(container.read(activeUserIdProvider), isNull);

      await container.read(guestModeProvider.notifier).enterGuestMode();

      expect(container.read(isGuestSessionProvider), isTrue);
      expect(container.read(activeUserIdProvider), guestUserId);
      expect(
        container.read(taskRepositoryProvider),
        isA<LocalTaskRepository>(),
      );
      expect(
        container.read(taskNotificationRepositoryProvider),
        isA<LocalNotificationRepository>(),
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(isGuestModeKey), isTrue);

      await container.read(guestModeProvider.notifier).exitGuestMode();
      expect(container.read(isGuestSessionProvider), isFalse);
      expect(container.read(activeUserIdProvider), isNull);
      expect(prefs.getBool(isGuestModeKey), isNull);
    });

    test('Firebase user takes precedence over guest mode flag', () {
      final container = ProviderContainer(
        overrides: [
          initialGuestModeProvider.overrideWithValue(true),
          currentUserProvider.overrideWithValue(_fakeAuthUser),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(isGuestSessionProvider), isFalse);
      expect(container.read(activeUserIdProvider), 'firebase-uid-123');
    });

    test('SessionCleanupHelper clears stale guest flag on fresh install',
        () async {
      SharedPreferences.setMockInitialValues({isGuestModeKey: true});

      await SessionCleanupHelper.clearStaleSessionOnFreshInstall(
        signOut: () async {},
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(isGuestModeKey), isNull);
      expect(prefs.getBool(SessionCleanupHelper.hasRunBeforeKey), isTrue);
    });
  });

  group('Guest UI screens', () {
    testWidgets('SignInScreen shows Continue as Guest and enters guest mode',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final fakeNotificationRepo = _FakeNotificationRepository();

      final container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWithValue(null),
          taskNotificationRepositoryProvider.overrideWithValue(fakeNotificationRepo),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SignInScreen()),
        ),
      );

      final guestButton = find.text('Continue as Guest');
      expect(guestButton, findsOneWidget);

      await tester.ensureVisible(guestButton);
      await tester.tap(guestButton);
      await tester.pumpAndSettle();

      expect(container.read(guestModeProvider), isTrue);
      expect(container.read(isGuestSessionProvider), isTrue);
    });

    testWidgets('AccountsScreen renders Guest Mode and Sign In / Register',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialGuestModeProvider.overrideWithValue(true),
            currentUserProvider.overrideWithValue(null),
          ],
          child: const MaterialApp(home: AccountsScreen()),
        ),
      );

      expect(find.text('Guest Mode'), findsOneWidget);
      expect(find.text('Sign In / Register'), findsOneWidget);
      expect(find.text('Sign Out'), findsNothing);
    });

    testWidgets('SettingsScreen shows Delete Guest Data and clears local data',
        (tester) async {
      final fakeTaskRepo = _FakeTaskRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialGuestModeProvider.overrideWithValue(true),
            currentUserProvider.overrideWithValue(null),
            taskRepositoryProvider.overrideWithValue(fakeTaskRepo),
          ],
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );

      expect(find.text('Delete Guest Data'), findsOneWidget);
      expect(find.text('Delete Account'), findsNothing);

      await tester.tap(find.text('Delete Guest Data'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Guest Data?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(fakeTaskRepo.deletedUserDataIds, [guestUserId]);
      expect(
        find.text('All local guest data has been deleted.'),
        findsOneWidget,
      );
    });
  });
}
